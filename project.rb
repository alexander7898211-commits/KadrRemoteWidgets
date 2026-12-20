require 'xcodeproj'
project = Xcodeproj::Project.new('Widgets.xcodeproj')
def setup(project, name, kind, id, files)
  target = project.new_target(kind, name, :ios, '17.0')
  files.each { |f| target.source_build_phase.add_file_reference(project.main_group.new_file(f)) }
  target.build_configurations.each do |c|
    s = c.build_settings
    s['PRODUCT_BUNDLE_IDENTIFIER'] = id
    s['TARGETED_DEVICE_FAMILY'] = '1'
    s['SWIFT_VERSION'] = '5.0'
    s['MARKETING_VERSION'] = '1.7.0'
    s['CURRENT_PROJECT_VERSION'] = '11'
    s['CODE_SIGNING_ALLOWED'] = 'NO'
    s['GENERATE_INFOPLIST_FILE'] = 'YES'
    s['SWIFT_EMIT_LOC_STRINGS'] = 'YES'
    s['SWIFT_ACTIVE_COMPILATION_CONDITIONS'] = '$(inherited)' + (kind == :application ? ' HOST' : '') + (ENV['SIM_TEST'] ? ' SIM_TEST' : '')
    s['OTHER_LDFLAGS'] = ['$(inherited)', '-Wl,-no_adhoc_codesign']
    s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks','@executable_path/../../Frameworks']
    if kind == :application
      s['SWIFT_OBJC_BRIDGING_HEADER'] = 'Host/Bridge.h'
      s['OTHER_LDFLAGS'].concat(['-L$(SRCROOT)/link','-lRemoteCore'])
    else
      s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
      s['INFOPLIST_FILE'] = 'Widget.plist'
    end
    if ENV['SIM_TEST']
      s.delete('OTHER_LDFLAGS')
      s.delete('SWIFT_OBJC_BRIDGING_HEADER')
      s.delete('CODE_SIGNING_ALLOWED')
      s['INFOPLIST_KEY_UIApplicationSceneManifest_Generation']='YES' if kind == :application
      s['INFOPLIST_KEY_UILaunchScreen_Generation']='YES' if kind == :application
    end
  end
  target
end
base = 'app.kadr.personal.remote'
simulation = ENV['SIM_TEST']
host = setup(project,'KadrRemoteTV',:application,base,simulation ? ['Simulator/TestApp.swift','Shared/Press.swift'] : ['Host/main.swift','Shared/Press.swift'])
ext = setup(project,'KadrControls',:app_extension,base+'.controls',Dir['Widgets/*.swift']+['Shared/Press.swift'])
if simulation
  host.add_dependency(ext)
  phase = host.new_copy_files_build_phase('Embed App Extensions')
  phase.symbol_dst_subfolder_spec = :plug_ins
  phase.add_file_reference(ext.product_reference)
  tests = project.new_target(:ui_test_bundle,'HomeTests',:ios,'17.0')
  tests.add_dependency(host)
  tests.source_build_phase.add_file_reference(project.main_group.new_file('Simulator/Home.swift'))
  tests.build_configurations.each do |c|
    c.build_settings.merge!({'TEST_TARGET_NAME'=>'KadrRemoteTV','SWIFT_VERSION'=>'5.0',
      'GENERATE_INFOPLIST_FILE'=>'YES','PRODUCT_BUNDLE_IDENTIFIER'=>base+'.uitests'})
  end
  scheme = Xcodeproj::XCScheme.new
  scheme.add_build_target(host)
  scheme.add_test_target(tests)
  scheme.set_launch_target(host)
  scheme.save_as(project.path,'Home',true)
end
project.save
