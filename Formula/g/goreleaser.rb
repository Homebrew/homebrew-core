class Goreleaser < Formula
  desc "Deliver Go binaries as fast and easily as possible"
  homepage "https://goreleaser.com/"
  url "https://github.com/goreleaser/goreleaser.git",
      tag:      "v2.20.6",
      revision: "2d96a9c89438b9655b82562b95d986f40caee54c"
  license "MIT"
  head "https://github.com/goreleaser/goreleaser.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "458928950a93cf753ca8533b6881d3471b39d6af7bb23495976ede56febb2bc7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e1003945230648d828a46f489a404b48f479860f979610e0f64ab4bd571e2794"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5c4b31776e2f69d1b714dd9a37d877e12b3b04a5fed2bd1746e821ecf393212b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9476751b78f9deb1e1001c44d688fdcf34672870c2f3337aaffb90b0db797084"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8dc3f188be5aac2f37a3aec08255327a5aac1844a90433fc09bb4cb7f01fea5b"
    sha256 cellar: :any,                 x86_64_linux:      "bb1951e42680d368ffcd5ba56f192584f995b041af92d13e6ee414ab9bf6ad1d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)

    generate_completions_from_executable(bin/"goreleaser", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goreleaser -v 2>&1")
    assert_match "thanks for using GoReleaser!", shell_output("#{bin}/goreleaser init --config=.goreleaser.yml 2>&1")
    assert_path_exists testpath/".goreleaser.yml"
  end
end
