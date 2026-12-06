class Goreleaser < Formula
  desc "Deliver Go binaries as fast and easily as possible"
  homepage "https://goreleaser.com/"
  url "https://github.com/goreleaser/goreleaser.git",
      tag:      "v2.20.5",
      revision: "1ec3e871b52d9b0783d55e07d05f456a6b461755"
  license "MIT"
  head "https://github.com/goreleaser/goreleaser.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3e176aebd9ae7911b8f0a165b664d8de6081f2b1a35a01aca794471f3bd3ff64"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed158b8fcb929e4154d83d93a8a7975bed62780e4a4d8cee427d68c63f07ff62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e9c6bac90d248cb4443c2983b8649e63417ea89ef9373dcc4f07876631c73734"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "72704d375cdaee9cb8eb38e6c13343911ebfc78deeb4dc8d125cdd9e7880fb35"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a004a443d5027c61d957bcd0396472582221bada9ca9e50707525b929d6e449e"
    sha256 cellar: :any,                 x86_64_linux:      "d9939aaa4df2cf28cf16535fa51b4850a6fda39d65b408dd5a9e612e50522586"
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
