class PhraseCli < Formula
  desc "Tool to interact with the Phrase API"
  homepage "https://phrase.com/"
  url "https://github.com/phrase/phrase-cli/archive/refs/tags/2.78.1.tar.gz"
  sha256 "5b9ef726be3aa50d8eb67695761ad49207b9e810962876f3df92dc848aad1aec"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "578814abe43e3c3074d5d66b60f7e3711b6c26462a9c19d0789010c0e99ce210"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d91781c8f5b3f310d05af8091e3eee93a68af22f530cd7f6273038f7b312590"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d91781c8f5b3f310d05af8091e3eee93a68af22f530cd7f6273038f7b312590"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9d91781c8f5b3f310d05af8091e3eee93a68af22f530cd7f6273038f7b312590"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4f925597bedb3822f330ffcd3ffd83c52918c18435fbdb72ffa0e7fcde2b9c68"
    sha256 cellar: :any,                 x86_64_linux:      "5e060e709d7379a4f491bf21ab00ca79885f3c5dadc9b11ddca5128aea6509d5"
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
