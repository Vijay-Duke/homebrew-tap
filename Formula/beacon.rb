class Beacon < Formula
  desc "macOS screen laser pointer for presentations and screen sharing"
  homepage "https://github.com/Vijay-Duke/beacon"
  url "https://github.com/Vijay-Duke/beacon/archive/refs/tags/v1.0.tar.gz"
  sha256 "5e208fcbd6e17dff6ed15aefe3c88bfd8d2cd8b91acf8a8f4eb1cc23ecfc2d4d"
  license "MIT"

  depends_on xcode: ["15.0", :build]
  depends_on macos: :sonoma

  def install
    system "swift", "build", "-c", "release", "--disable-sandbox"
    bin.install ".build/release/Beacon" => "beacon"

    # Create app bundle
    app = prefix/"Beacon.app/Contents"
    (app/"MacOS").mkpath
    (app/"Resources").mkpath
    cp ".build/release/Beacon", app/"MacOS/Beacon"
    cp "Sources/Beacon/Resources/AppIcon.icns", app/"Resources/AppIcon.icns"

    (app/"Info.plist").write <<~PLIST
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
          <key>CFBundleExecutable</key>
          <string>Beacon</string>
          <key>CFBundleIdentifier</key>
          <string>com.beacon.app</string>
          <key>CFBundleName</key>
          <string>Beacon</string>
          <key>CFBundleVersion</key>
          <string>#{version}</string>
          <key>CFBundleShortVersionString</key>
          <string>#{version}</string>
          <key>LSUIElement</key>
          <true/>
          <key>CFBundlePackageType</key>
          <string>APPL</string>
          <key>CFBundleIconFile</key>
          <string>AppIcon</string>
          <key>NSHighResolutionCapable</key>
          <true/>
      </dict>
      </plist>
    PLIST
  end

  def post_install
    # Link app bundle to ~/Applications for easy access
    app_target = File.expand_path("~/Applications/Beacon.app")
    unless File.exist?(app_target)
      FileUtils.ln_sf(prefix/"Beacon.app", app_target)
    end
  end

  def caveats
    <<~EOS
      Beacon has been installed as a command-line binary and as an app bundle.

      To launch:
        beacon          # from terminal
        open #{prefix}/Beacon.app  # as an app

      A symlink has been created at ~/Applications/Beacon.app

      On first launch, grant Accessibility permission:
        System Settings > Privacy & Security > Accessibility
    EOS
  end

  test do
    assert_predicate bin/"beacon", :executable?
  end
end
