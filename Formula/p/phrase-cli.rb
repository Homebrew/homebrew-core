class PhraseCli < Formula
  desc "Tool to interact with the Phrase API"
  homepage "https://phrase.com/"
  url "https://github.com/phrase/phrase-cli/archive/refs/tags/2.81.0.tar.gz"
  sha256 "b1bf743c7382a81a3c23e8de89f6a33866c295cf4a4c140e7db2e21f395bc47c"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "ae287fb164d946ce31dcbf4679af21ce15f1ffb65e152a1be5e79f197038e21e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4325082b3311dab0f9d973637ba810b9ca79d5e89ef5b39def522e352468686e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4325082b3311dab0f9d973637ba810b9ca79d5e89ef5b39def522e352468686e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4325082b3311dab0f9d973637ba810b9ca79d5e89ef5b39def522e352468686e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f3487dc77a072f8a89ea496edbf4bd539b74f7d00c42e031582b04280d9c5dcd"
    sha256 cellar: :any,                 x86_64_linux:      "45e6c341ce89f51aca702f6fcabbad510d9dbb64b88a0f6f08c84ddaa690950e"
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
