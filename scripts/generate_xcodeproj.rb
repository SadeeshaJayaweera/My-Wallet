#!/usr/bin/env ruby
# Generates WalletTrack.xcodeproj with iOS 17+ app, unit test, and UI test targets.

require 'fileutils'
require 'xcodeproj'

ROOT = File.expand_path('..', __dir__)
PROJECT_PATH = File.join(ROOT, 'WalletTrack.xcodeproj')
FileUtils.rm_rf(PROJECT_PATH)

project = Xcodeproj::Project.new(PROJECT_PATH)
project.root_object.attributes['LastSwiftUpdateCheck'] = '1600'
project.root_object.attributes['LastUpgradeCheck'] = '1600'

project.build_configurations.each do |config|
  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
  config.build_settings['SWIFT_VERSION'] = '5.10'
  config.build_settings['CODE_SIGNING_ALLOWED'] = 'NO' if ENV['CI']
end

app = project.new_target(:application, 'WalletTrack', :ios, '17.0')
unit = project.new_target(:unit_test_bundle, 'WalletTrackTests', :ios, '17.0')
ui = project.new_target(:ui_test_bundle, 'WalletTrackUITests', :ios, '17.0')

unit.add_dependency(app)
ui.add_dependency(app)

app.build_configurations.each do |config|
  s = config.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.sadeeshajayaweera.wallettrack'
  s['GENERATE_INFOPLIST_FILE'] = 'YES'
  s['INFOPLIST_KEY_CFBundleDisplayName'] = 'WalletTrack'
  s['INFOPLIST_KEY_UIApplicationSceneManifest_Generation'] = 'YES'
  s['INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents'] = 'YES'
  s['INFOPLIST_KEY_UILaunchScreen_Generation'] = 'YES'
  s['INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone'] =
    'UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight'
  s['ASSETCATALOG_COMPILER_APPICON_NAME'] = 'AppIcon'
  s['ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME'] = 'AccentColor'
  s['STRING_CATALOG_GENERATE_SYMBOLS'] = 'YES'
  s['SWIFT_EMIT_LOC_STRINGS'] = 'YES'
  s['ENABLE_USER_SCRIPT_SANDBOXING'] = 'YES'
end

unit.build_configurations.each do |config|
  s = config.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.sadeeshajayaweera.wallettrack.tests'
  s['GENERATE_INFOPLIST_FILE'] = 'YES'
  s['BUNDLE_LOADER'] = '$(TEST_HOST)'
  s['TEST_HOST'] = '$(BUILT_PRODUCTS_DIR)/WalletTrack.app/WalletTrack'
  s['LD_RUNPATH_SEARCH_PATHS'] = '$(inherited) @executable_path/Frameworks @loader_path/Frameworks'
end

ui.build_configurations.each do |config|
  s = config.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.sadeeshajayaweera.wallettrack.uitests'
  s['GENERATE_INFOPLIST_FILE'] = 'YES'
  s['TEST_TARGET_NAME'] = 'WalletTrack'
  s['LD_RUNPATH_SEARCH_PATHS'] = '$(inherited) @executable_path/Frameworks @loader_path/Frameworks'
end

def add_files(group, dir, target, exts, resource_exts = [])
  Dir.children(dir).sort.each do |entry|
    next if entry.start_with?('.')
    path = File.join(dir, entry)
    if File.directory?(path) && !entry.end_with?('.xcassets')
      sub = group.new_group(entry, entry)
      add_files(sub, path, target, exts, resource_exts)
    elsif exts.any? { |ext| entry.end_with?(ext) }
      ref = group.new_file(entry)
      target.source_build_phase.add_file_reference(ref)
    elsif resource_exts.any? { |ext| entry.end_with?(ext) }
      ref = group.new_file(entry)
      target.resources_build_phase.add_file_reference(ref)
    end
  end
end

app_group = project.main_group.new_group('WalletTrack', 'WalletTrack')
add_files(app_group, File.join(ROOT, 'WalletTrack'), app, ['.swift'], ['.xcassets', '.xcstrings'])

unit_group = project.main_group.new_group('WalletTrackTests', 'WalletTrackTests')
add_files(unit_group, File.join(ROOT, 'WalletTrackTests'), unit, ['.swift'])

ui_group = project.main_group.new_group('WalletTrackUITests', 'WalletTrackUITests')
add_files(ui_group, File.join(ROOT, 'WalletTrackUITests'), ui, ['.swift'])

[app, unit, ui].each { |target| target.frameworks_build_phase.clear }
project.frameworks_group.recursive_children_groups.each do |grp|
  grp.files.each(&:remove_from_project)
end

%w[WalletCore WalletParser WalletIntelligence WalletForecasting WalletAI].each do |pkg_name|
  pkg_ref = project.new(Xcodeproj::Project::Object::XCLocalSwiftPackageReference)
  pkg_ref.relative_path = "Packages/#{pkg_name}"
  project.root_object.package_references << pkg_ref

  [app, unit].each do |target|
    prod = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
    prod.package = pkg_ref
    prod.product_name = pkg_name
    target.package_product_dependencies << prod

    bf = project.new(Xcodeproj::Project::Object::PBXBuildFile)
    bf.product_ref = prod
    target.frameworks_build_phase.files << bf
  end
end

scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(app)
scheme.add_test_target(unit)
scheme.add_test_target(ui)
scheme.set_launch_target(app)
project.save
scheme.save_as(PROJECT_PATH, 'WalletTrack', true)
puts "Generated #{PROJECT_PATH}"
