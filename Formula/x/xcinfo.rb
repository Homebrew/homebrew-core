class Xcinfo < Formula
  desc "Tool to get information about and install available Xcode versions"
  homepage "https://github.com/XcodeReleasesOrg/xcinfo"
  url "https://github.com/XcodeReleasesOrg/xcinfo/archive/refs/tags/3.0.0.tar.gz"
  sha256 "00706f8cb69c36db3e3d99b10d2520adbbd046a63e568e91c9b8461ce84e1337"
  license "LGPL-3.0-only"
  head "https://github.com/XcodeReleasesOrg/xcinfo.git", branch: "master"

  bottle do
    manifest_sha256 "36b4df33a25e54b3547ecb6b234c201da419070406a123e3f71db0a56d045b6a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e1fb15def9a9c2fc3bd34f465123adf8877efd015f5f140cfa786d50e8ed9d3a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a9568dea3dcc230721074e4fe8c6cae2332c9a879120303f6dc3da649eac7a7d"
  end

  depends_on xcode: ["27.0", :build]
  depends_on arch: :arm64
  depends_on macos: :tahoe # aligned to build Xcode as cannot cross-compile

  deny_network_access!

  def fetch
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    system "swift", "build", *std_swift_args
    bin.install ".build/release/xcinfo"
  end

  test do
    (testpath/"Xcode.xip").write "not an archive"
    output = shell_output("#{bin}/xcinfo extract #{testpath}/Xcode.xip -i #{testpath} --json 2>&1", 6)
    assert_match "Xcode.xip is not a .xip or .aea archive.", output

    assert_match version.to_s, shell_output("#{bin}/xcinfo --version")
  end
end
