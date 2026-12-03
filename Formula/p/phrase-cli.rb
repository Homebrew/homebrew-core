class PhraseCli < Formula
  desc "Tool to interact with the Phrase API"
  homepage "https://phrase.com/"
  url "https://github.com/phrase/phrase-cli/archive/refs/tags/2.79.0.tar.gz"
  sha256 "24d8772fe386317152cf577a714bcfb3614d7bf3a5cbbdc29342b9ab1213b71e"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "37c668a1e06b6c649d3b912ac8a704c278f5fb92cabbb85f889b3720849239ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "35645138b9aacb33fa0d49e47f0809221f3c3cf422398ab194abe4d6eb9a1f24"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "35645138b9aacb33fa0d49e47f0809221f3c3cf422398ab194abe4d6eb9a1f24"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "35645138b9aacb33fa0d49e47f0809221f3c3cf422398ab194abe4d6eb9a1f24"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4c6d16fc107419e324508107d6a94bef4828175bd770be252d8dba8bf647e8d9"
    sha256 cellar: :any,                 x86_64_linux:      "a2efd8933353cd2f1a96de16a92ecdb5ee930a745672a8a49ebf47890bb7b70e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/phrase/phrase-cli/cmd.PHRASE_CLIENT_VERSION=#{version}]
    system "go", "build", *std_go_args(ldflags:)
    bin.install_symlink "phrase-cli" => "phrase"

    generate_completions_from_executable(bin/"phrase", "completion", shells: [:bash])
  end

  test do
    assert_match "ERROR: no targets for download specified", shell_output("#{bin}/phrase pull 2>&1", 1)
    assert_match version.to_s, shell_output("#{bin}/phrase version")
  end
end
