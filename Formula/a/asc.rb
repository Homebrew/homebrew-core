class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.22.0.tar.gz"
  sha256 "5e0e2cde80aa12c31e2a9fe2da45f93ebd10e72f1437328eaea187dbcc4bbef4"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "074c130611697edaf0a7ce774ea26497b5ea367efbc82f5dab605f20b1ed23f0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8973eed0e7440bf1e83d2ad02a028486b70e7fd5efcf26f5a57c8db6f2733a74"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e6b558b201bef61c72b96003f0d9f9be5c45c32171403b86919624ccc736e88f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e43f06db4b26fe5e17de28d0206d46da635fdec93dea2c797912b3226a7e66fe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "503cd822f21e06a973d88e79ee9587ee7d4d1b177452df39b95255137f616f24"
    sha256 cellar: :any,                 x86_64_linux:      "0925f2c95aea7d86000ea545d68c50300107731a8400e32616e744db67fa7347"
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
