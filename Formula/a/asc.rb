class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.10.0.tar.gz"
  sha256 "0169f2bb79ac02e0d1aae07d7680180c30bc0b5de3685d2a1adc410d9c2288d9"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "36ecb75c8a12e185a7e8c4aa1b7bb2734bac5b8c6884639d7d5c0ebceba2db13"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ecc3fefe5a777f430ca48a0d9e40e4d37e1a483fc159558968a50c362262f31f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "981aeaf322bfe084ac2edc9b5f27e60cd98677f6776bc377a890d03e5c26c5b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1e12acd9a4f5f0bc21cc54df95b7e82f38b5a4eb5c5f67195e599431c1ec48bd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "99ee3b28008d1d659c0393a3c8b88c05046e218228922615db3d0e53d6aa6e79"
    sha256 cellar: :any,                 x86_64_linux:      "01f0bd504dbe4a844432d1299ac65025d5d3c44a7dfb040307e239e6cc640dc5"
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
