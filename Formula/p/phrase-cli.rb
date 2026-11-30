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
    manifest_sha256 "671f21c8703b64162fcc27fd8425036ee483936a6ed5ec94083ea6669627645a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6b473e036b4d16af9b0cf146a88b55f92b62c44b379c51db3b8462f4bd48981b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b473e036b4d16af9b0cf146a88b55f92b62c44b379c51db3b8462f4bd48981b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6b473e036b4d16af9b0cf146a88b55f92b62c44b379c51db3b8462f4bd48981b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "01a4e8eb10a423d99229337f9483c7a48af8d3d8dc5ca23d4302454ebf642e55"
    sha256 cellar: :any,                 x86_64_linux:      "6d069393bd102ff36cfdd47c8fc8c96cc8b65930303efcefa81737fc4be1a450"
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
