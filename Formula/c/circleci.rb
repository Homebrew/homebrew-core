class Circleci < Formula
  desc "Official command-line tool for CircleCI"
  homepage "https://cli.circleci.com"
  # Updates should be pushed no more frequently than once per week.
  url "https://github.com/CircleCI-Public/circleci-cli.git",
      tag:      "v1.23.0",
      revision: "0acdbe2d3fdbb802d2f7099fd26daef64215857a"
  license "MIT"
  head "https://github.com/CircleCI-Public/circleci-cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c2c42bfdc51b6355465345a2cd1c75b3432d472006c5f43a17cfdce8208a284b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "794977e5f1bb3ca83219f0f399feeb1de8f7ce98b1871b1f1520a22e0b65af85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ab7fdc4affeabcf71bdfdc0f9943629ce4863f2ab995119a5af813325020c21"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "91ded5e3bf7b587651902d9d435bc7ee0e9a9b14b04db48ba32bd5a4b7f77e3e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "942c6907be1f6ca1561ac57ed2f2e5bef7d0e74698ece1a9e963d18931cda043"
    sha256 cellar: :any,                 x86_64_linux:      "b4236a980ff3820e4516a279e205446c3126d8c681645dd94ccec57e7900204f"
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
