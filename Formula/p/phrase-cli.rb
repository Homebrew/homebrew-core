class PhraseCli < Formula
  desc "Tool to interact with the Phrase API"
  homepage "https://phrase.com/"
  url "https://github.com/phrase/phrase-cli/archive/refs/tags/2.78.0.tar.gz"
  sha256 "57f739d42c16026a288ab9d0a752d59a552bf42af01e56e69e0c7e1ba70e109a"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "d5d056d9d5fc97911e1127956233c53a149d1b7e65dbd6c093025b78019351d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e165ea51c3efa74ad2691160c73afde6b87c20f3bf36913354571962f7824211"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e165ea51c3efa74ad2691160c73afde6b87c20f3bf36913354571962f7824211"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e165ea51c3efa74ad2691160c73afde6b87c20f3bf36913354571962f7824211"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6cc2e952d281d9b6c743fc4d090caa463565e4d4b819ec9b18b333886c7eb996"
    sha256 cellar: :any,                 x86_64_linux:      "0aaef01390eb4bf467dbc288a9988e14ac35685e47055db69157385a2c79be27"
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
