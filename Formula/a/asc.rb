class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.21.6.tar.gz"
  sha256 "888dc39f26b261a2744cd21dc636c7d0cbf080b523b24e45ae1cb5ed05e955d4"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "3a70daab937b95f68cfae5ee771a4be9535a8e4e2c5333064ae4784015a61042"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "35ed76b1be34253c4354c06a71c6a12ca3b467d30798b3f191ed7d38ead10b31"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d21450a25e3d969fac99350785f0a7f60f293d03979e6a8d619c37e97180eb32"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6562b1bc41a9fe5aea88bd765857b2487d4b3cdfaa5eae06faeeb4ef854f83e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6f430fe5a30abd02ab4fb6455dd73db62265f0d45ad7475e3da6e04836cc7ee2"
    sha256 cellar: :any,                 x86_64_linux:      "cd92a963872ed6496cb825c433366dca69000f98a51df4d51f2baac9f27e585c"
  end

  depends_on "go" => :build

  conflicts_with "asccli", because: "both install `asc` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"asc", "completion", "--shell")
  end

  test do
    system bin/"asc", "init", "--path", testpath/"ASC.md", "--link=false"
    assert_path_exists testpath/"ASC.md"
    assert_match "asc cli reference", (testpath/"ASC.md").read
    assert_match version.to_s, shell_output("#{bin}/asc version")
  end
end
