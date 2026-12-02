class Httrack < Formula
  desc "Website copier/offline browser"
  homepage "https://www.httrack.com/"
  url "https://github.com/xroche/httrack/releases/download/3.52.0/httrack-3.52.0.tar.gz"
  sha256 "b88b280c56de520ff0dc4edee2c678bc1ad3a7fd8538021754d78b9469ccb6c2"
  license "GPL-3.0-or-later" => { with: "openvpn-openssl-exception" }

  bottle do
    manifest_sha256 "732be85af48dc41183e72c96f33872a1d269d582621c110535163995935def30"
    sha256 arm64_golden_gate: "fb9f60ac1f4888ea76601466298a243f0f8ea5b0460280112a57909b5a7bffc2"
    sha256 arm64_tahoe:       "b4c153e3759a733b28efae07a295cd756e928369acda50eb5e052b30ec83c161"
    sha256 arm64_sequoia:     "7ae308bee7e8081f33f9e9aff409a05660c3efaf5f150b4a01ae80ab218fc99b"
    sha256 arm64_linux:       "9b77223a61d15e389d9c980b9d1a4a9447d43d482a3da93dc9c235e4979cfea5"
    sha256 x86_64_linux:      "bc093b06af452f7dd960da035d6b50aea865123c65df5d2791a2b2280d7345f2"
  end

  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    ENV.deparallelize
    ENV.append "LDFLAGS", "-Wl,-rpath,#{lib}" if OS.mac?

    system "./configure", "--disable-dependency-tracking", "--prefix=#{prefix}"
    system "make", "install"
    # Gnome integration is inert on macOS, but Linux desktops use it
    rm_r(Dir["#{share}/{applications,pixmaps,icons,metainfo}"]) if OS.mac?
  end

  test do
    download = "https://raw.githubusercontent.com/Homebrew/homebrew/65c59dedea31/.yardopts"
    system bin/"httrack", download, "-O", testpath
    assert_path_exists testpath/"raw.githubusercontent.com"
  end
end
