class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.25.0.tar.gz"
  sha256 "69c4c4d56b784360fca6d66f90b30d5619a1e042b2e31fbc5182c3f955afbb29"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "f1fb17fd2461dd11b02a3a5a5ade85079787880f4f6beea153315007f0cd7d28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e11f9e55acf66e8d6fb6c15e41c879e81ddab7215b5bad7545ebc8e6d9e33bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82289ef421205ef58bc8335a23368f317052b7bc63c609e3473376b8164f4a36"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ca32e7852dedf1a28771fe4045ddb0788baf09e68f3c73bd48b5a45c281c6edb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a01282c931bdeb8b9ef8b27a1ac23ed5714bf2acb868a32cbc77895a1b709cbc"
    sha256 cellar: :any,                 x86_64_linux:      "8513c94432a72b1384339c8f0b4715751ddfae81344ca9e42437cd7fec4a2164"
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
