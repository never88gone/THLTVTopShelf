Pod::Spec.new do |s|
  s.name             = 'THLTVTopShelf'
  s.version          = '2.1.1'
  s.summary          = 'A reusable tvOS Top Shelf picker, themeable configurator, built-in catalog, and Extension content provider.'
  s.description      = <<-DESC
    THLTVTopShelf provides a complete, themeable tvOS Top Shelf picker UI (UIKit + SwiftUI),
    built-in Top Shelf templates and artwork renderer, App Group persistence, and a ready-to-use
    TVTopShelfContentProvider base class so any tvOS app can configure and display Top Shelf content.
  DESC

  s.homepage         = 'https://github.com/never88gone/THLTVTopShelf'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'THLTV' => 'support@thltv.com' }
  s.source           = { :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => s.version.to_s }

  s.platform         = :tvos, '16.0'
  s.swift_versions   = ['5.9', '6.0']

  s.source_files     = 'Sources/THLTVTopShelf/**/*.swift'
  s.resource_bundles = {
    'THLTVTopShelfResources' => ['Sources/THLTVTopShelf/Resources/**/*']
  }
  s.preserve_paths   = 'AppIcons/**/*', 'Scripts/**/*'
  s.frameworks       = 'UIKit', 'SwiftUI', 'TVServices', 'CoreGraphics', 'AVFoundation', 'CoreImage', 'Network', 'Security'
  s.requires_arc     = true
end
