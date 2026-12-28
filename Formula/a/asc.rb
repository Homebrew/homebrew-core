class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.23.1.tar.gz"
  sha256 "9fa9b349bcac5e5bdbef9c68bfc2324be856087c5b46423dd62e5a50c3885b31"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "f821f209b05ed6a69c0adf5653413a11a22a3927c431217dc91cbdbbc731f1e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7ce3f7a8ac9d66f9edaccca5ef6d0ee22c7236b9f42dd3bcdf62854ebf5b3aa3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ccc4e07a50881037dbf90ff0ddb7910f94fd9d427b9ab42de4d1a8460b59a3d8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bc51223b1d4648534f3fb96e037f55bd097bb89ec5a52bb725eec3f6ca29d50e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e6f442028a57ab290b1ef94862861b993db0c735082680c7d3f6be8f7c99f819"
    sha256 cellar: :any,                 x86_64_linux:      "0b5ef5b1f7bfd80a07656e31e873d76502ae10c050b769cc84df51a4441017ad"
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
