class Circleci < Formula
  desc "Official command-line tool for CircleCI"
  homepage "https://cli.circleci.com"
  # Updates should be pushed no more frequently than once per week.
  url "https://github.com/CircleCI-Public/circleci-cli.git",
      tag:      "v1.22.0",
      revision: "3fdbffc9fdea743d12bf33d8cef5eccd4ae80912"
  license "MIT"
  head "https://github.com/CircleCI-Public/circleci-cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2acea8761fdf6006ad801dfe4b38360be6352fb19471aca2521bf973c61cbde4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "02989b81065c9a0fd628bf9b4e7946871d449cf1f30827236f6159c7f0915d27"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9af525ffc7771fcbfa6065b0ab68a383984b8015a808f572c1b1a0ae42fd067e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0286357dcee4cab49d59068e13b04ca74be8addb9c337dd1e85e579f6b66a060"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "12ed246392b98695f7f56c258a4c941a629b3b96db57a4ce7e9d4261bddc0e7e"
    sha256 cellar: :any,                 x86_64_linux:      "de06c9533f5997ecee914ccc5bfd169828f67a89b9a522cfcb6725f6436957b7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/circleci"

    generate_completions_from_executable(bin/"circleci", "completion")
    system bin/"circleci", "man", "--output", man1/"circleci.1"
  end

  test do
    ENV["DO_NOT_TRACK"] = "1"
    # assert basic script execution
    assert_match(/^circleci #{version} \(\h{12}\)$/, shell_output("#{bin}/circleci version").strip)
    (testpath/".circleci.yml").write("{version: 2.1}")
    output = shell_output("#{bin}/circleci config pack #{testpath}/.circleci.yml")
    assert_match "version: 2.1", output
  end
end
