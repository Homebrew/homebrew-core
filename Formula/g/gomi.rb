class Gomi < Formula
  desc "Functions like rm but with the ability to restore files"
  homepage "https://gomi.dev"
  url "https://github.com/babarot/gomi/archive/refs/tags/v1.14.2.tar.gz"
  sha256 "3a87d46ee83b878dbeb3a2e0ab4be1fccdf795b27abb215ecce4b2eb67af1e23"
  license "MIT"
  head "https://github.com/babarot/gomi.git", branch: "main"

  bottle do
    manifest_sha256 "f607174ae2ba74175bc89f36f26d461fe8f8d0c0beac0236c8a357495f8f26dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6bad0820d56ec15b018680a36837450d4c562d375c6672eb218ed595062b4c22"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6bad0820d56ec15b018680a36837450d4c562d375c6672eb218ed595062b4c22"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6bad0820d56ec15b018680a36837450d4c562d375c6672eb218ed595062b4c22"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f10c16772c73b395a70eb26f9ed12df0b62511b6c4cc8caa4ae73351477da6de"
    sha256 cellar: :any,                 x86_64_linux:      "99384c436da4a8de0056e27b925fbd10df04e65a54e94039240aabff762888ba"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=v#{version}
      -X main.revision=#{tap.user}
      -X main.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    ENV["TMPDIR"] = testpath

    # Create a trash directory
    mkdir ".gomi"

    assert_match version.to_s, shell_output("#{bin}/gomi --version")

    (testpath/"trash").write <<~TEXT
      Homebrew
    TEXT

    # Restoring is done in an interactive prompt, so we only test deletion.
    assert_path_exists testpath/"trash"
    system bin/"gomi", "trash"
    refute_path_exists testpath/"trash"
  end
end
