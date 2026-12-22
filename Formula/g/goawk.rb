class Goawk < Formula
  desc "POSIX-compliant AWK interpreter written in Go"
  homepage "https://benhoyt.com/writings/goawk/"
  url "https://github.com/benhoyt/goawk/archive/refs/tags/v1.33.0.tar.gz"
  sha256 "94238a0fe644904c986657dc4710ecbdc7ea22339361dede2477c95d45ec211a"
  license "MIT"
  head "https://github.com/benhoyt/goawk.git", branch: "master"

  bottle do
    manifest_sha256 "e261fe1a4c950aef9cf084da9a0daef0c94807221c03df75ab18cacb65c65843"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "56d56bcfd5e7eb2b057b567f088ab470633f4d38e95fac7c2d61c2ef84df2b5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "56d56bcfd5e7eb2b057b567f088ab470633f4d38e95fac7c2d61c2ef84df2b5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56d56bcfd5e7eb2b057b567f088ab470633f4d38e95fac7c2d61c2ef84df2b5c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "36edd3b1716452683f5a1822ecc703f8b1b33b8b2a428fde40a253169dda0a5b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "cc66a4d950ea1dc165e73f23d90caabc390a5620ebf5755617c80a5a6aab29ee"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", *std_go_args
  end

  test do
    output = pipe_output("#{bin}/goawk '{ gsub(/Macro/, \"Home\"); print }' -", "Macrobrew")
    assert_equal "Homebrew", output.strip
  end
end
