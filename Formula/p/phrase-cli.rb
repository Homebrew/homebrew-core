class PhraseCli < Formula
  desc "Tool to interact with the Phrase API"
  homepage "https://phrase.com/"
  url "https://github.com/phrase/phrase-cli/archive/refs/tags/2.82.0.tar.gz"
  sha256 "c9925024b598890da92bc701dcd15717ad253d8c68e6c960aa8e5b351b094a51"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "abc828f041419d59e96c1d9d73a37ab194481c7e1cd95e309a7779983301fcb5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "842b6fda6d561a1d467629d7f00eaffc3a63a1e3a2de050e6ab0316ad55ef30b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "842b6fda6d561a1d467629d7f00eaffc3a63a1e3a2de050e6ab0316ad55ef30b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "842b6fda6d561a1d467629d7f00eaffc3a63a1e3a2de050e6ab0316ad55ef30b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0e8878c6d4d078bee898be933e75c4de92f7e9531e05eae8df6a06cebb3352c5"
    sha256 cellar: :any,                 x86_64_linux:      "77e8de57382a4e4758a0d76111fd9c950732c5cc7e7c4d6084f921f848276a85"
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
