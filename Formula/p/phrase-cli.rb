class PhraseCli < Formula
  desc "Tool to interact with the Phrase API"
  homepage "https://phrase.com/"
  url "https://github.com/phrase/phrase-cli/archive/refs/tags/2.84.0.tar.gz"
  sha256 "a01f9a0f5ecbd94965b0fd9643305a791a30cf0a5d7e0b278979791f0bb909ae"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "4b574bdc12b2fa9e3454e43a8986c126596d3d27b24f3f8fe352b7f6e6a11efa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "02952044204a0b147279d506ba07dc91335147a0b2d4fa5df0fc38912395fc09"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "02952044204a0b147279d506ba07dc91335147a0b2d4fa5df0fc38912395fc09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "02952044204a0b147279d506ba07dc91335147a0b2d4fa5df0fc38912395fc09"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6a7e01ecbe18c9603be74218fe55a3078630dfabc4d0f1096ac3043b848c70e6"
    sha256 cellar: :any,                 x86_64_linux:      "7861efd2a69a083d0ab017f175a3fb703d5a27f10c5c8a71a25d7c84d26730e0"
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
