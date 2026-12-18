class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.21.1.tar.gz"
  sha256 "0eaf42eab880a59e8d0e466979f4ab5c5d014d6fbc3f18616b360e0dd0427a34"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "9909b60fa535b7340bcefd11c94964ac39208d87f090646d452cdda90cd26958"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "45ff6f3e37359cd522c1b5d6bb9366d63b63d6eb5ba663fd5c7feffd0f04e841"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "900c6b2c722256ec938390b2b057293253e67ab035de20ec6aa2efdb36eae48b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e22683c4c88c08850da81cd2cf9caf190b10480ee83d71a95eaf60d4f1d7268d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eef1f9f2be72bd722b657b6bbc367120706d4f5639229b1a36f1ab2380f5e5e4"
    sha256 cellar: :any,                 x86_64_linux:      "e9370c15eed125caa7387dc3537b1a20e2977c261fdf172b2024d27a725ad6e0"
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
