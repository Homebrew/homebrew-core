class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.8.0.tar.gz"
  sha256 "a020c3ee058cfd29b29a316d1aecd3bd4fc46e7d5f5c26ca0e002ddeca1780a7"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "6c401c25ec6253ffcf90b1ef52db2fda59d1a7c605bdf56993273876f4333dc5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9aa9d116f5431295b678922516f68cd04c8126ffa47e1c2ec6e80d36906a356e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "250f2fb563ab6fe9e0e82094b5afa550fd26cb01ff70fbf87c5ca253b1667172"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b52de7855e32cd940f5653fc36f59ea0fe8b2a43c55db5209bfb543901d5bdef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bd4cfa3b73426861620304c8601efdec31905c4a79c276dd07ac5d8f4d66d9ab"
    sha256 cellar: :any,                 x86_64_linux:      "81695f9338616698c0fc551e46c5a6ff51dbf1f997de44fec98a4355c377cda3"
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
