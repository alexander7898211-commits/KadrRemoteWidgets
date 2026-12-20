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
    s['MARKETING_VERSION'] = '1.6.0'
    s['CURRENT_PROJECT_VERSION'] = '9'
    s['CODE_SIGNING_ALLOWED'] = 'NO'
    s['GENERATE_INFOPLIST_FILE'] = 'YES'
    s['SWIFT_EMIT_LOC_STRINGS'] = 'YES'
    s['SWIFT_ACTIVE_COMPILATION_CONDITIONS'] = '$(inherited)' + (kind == :application ? ' HOST' : '') + (ENV['TARGETS'] == '1' ? ' HAS_TARGETS' : '')
    s['OTHER_LDFLAGS'] = ['$(inherited)', '-Wl,-no_adhoc_codesign']
    s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks','@executable_path/../../Frameworks']
    if kind == :application
      s['SWIFT_OBJC_BRIDGING_HEADER'] = 'Host/Bridge.h'
      s['OTHER_LDFLAGS'].concat(['-L$(SRCROOT)/link','-lRemoteCore'])
    else
      s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
      s['INFOPLIST_FILE'] = 'Widget.plist'
    end
  end
end
base = 'app.kadr.personal.remote'
setup(project,'KadrRemoteTV',:application,base,['Host/main.swift','Shared/Press.swift'])
setup(project,'KadrWidgets',:app_extension,base+'.widgets',Dir['Widgets/*.swift']+['Shared/Press.swift'])
project.save
