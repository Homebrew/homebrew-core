class PhraseCli < Formula
  desc "Tool to interact with the Phrase API"
  homepage "https://phrase.com/"
  url "https://github.com/phrase/phrase-cli/archive/refs/tags/2.80.0.tar.gz"
  sha256 "01f7546efdf876b1bc334c361d338417f480ef11723ed87159d520b984d98dc1"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "8b7291f853007ad73ca09ec6bfef7e8b6f311026cdf9cf50492cb728ce254f85"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9a9ccee90e4bdf280a51aaa9423f85add2b3cdbe8cdbdca84672e5ae88efb4e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a9ccee90e4bdf280a51aaa9423f85add2b3cdbe8cdbdca84672e5ae88efb4e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a9ccee90e4bdf280a51aaa9423f85add2b3cdbe8cdbdca84672e5ae88efb4e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8f26e5888f7555401866e1fb7a36e74932b7bcfefcbd169eb5eeaf16482403cd"
    sha256 cellar: :any,                 x86_64_linux:      "977e68b1569554b0d1eebfd3937022accd88eb6417e104ad340aa7776ddf8659"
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
