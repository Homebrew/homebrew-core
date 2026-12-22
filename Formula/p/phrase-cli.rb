class PhraseCli < Formula
  desc "Tool to interact with the Phrase API"
  homepage "https://phrase.com/"
  url "https://github.com/phrase/phrase-cli/archive/refs/tags/2.83.0.tar.gz"
  sha256 "47d3706c0494d5044681d1fe6f5cfca134c8e051a4897826e3f72a14875f0aee"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "4c6bf1d9b9d3206022952243c1de8d1e419c6a1866dfaf29811c9a265dc81648"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c7613928bd0d53c6fa132ca6fdc38bc5a717c7d493bc8681f909e81d0f644a85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c7613928bd0d53c6fa132ca6fdc38bc5a717c7d493bc8681f909e81d0f644a85"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c7613928bd0d53c6fa132ca6fdc38bc5a717c7d493bc8681f909e81d0f644a85"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f3b75789252de80f8cf43057c3a99b567508b1751148fa89bc4f572fc8591d9b"
    sha256 cellar: :any,                 x86_64_linux:      "fa53b3b162cc1a6786eb46927b7e6eeba7fad42ec5ff32a4cf3c6c9e120a25fe"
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
