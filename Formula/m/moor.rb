class Moor < Formula
  desc "Nice to use pager for humans"
  homepage "https://github.com/walles/moor"
  url "https://github.com/walles/moor/archive/refs/tags/v2.19.10.tar.gz"
  sha256 "97471c9ceebd2c61af01ae2e7d0ea6baf215743f0fd6a238bdb8d832162c9cfe"
  license "BSD-2-Clause"
  head "https://github.com/walles/moor.git", branch: "master"

  bottle do
    manifest_sha256 "f3666b2ddd9f7e3b9780fbd21b7ce10284a26ea15ef590f6e282123f4b06c6b5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bfad5c03ec99f1bbd7cab71801a27c19542bcb85551b6aaec5836aecb330435d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfad5c03ec99f1bbd7cab71801a27c19542bcb85551b6aaec5836aecb330435d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bfad5c03ec99f1bbd7cab71801a27c19542bcb85551b6aaec5836aecb330435d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "797ada4086a8509f56e1991e033f79e4ea01f499812e4f3ced0de52da001c15b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c4b3066417a9c3757fc26b0d097f828eb6ea2b03f06a18f4b3d29501721dd1df"
  end

  depends_on "go" => :build

  conflicts_with "moarvm", "rakudo-star", because: "both install `moar` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.versionString=v#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/moor"

    # Hint for moar users to start typing "moor" instead
    bin.install "scripts/moar"

    man1.install "moor.1"
  end

  test do
    # Test piping text through moor
    (testpath/"test.txt").write <<~EOS
      tyre kicking
    EOS
    assert_equal "tyre kicking", shell_output("#{bin}/moor test.txt").strip
  end
end
