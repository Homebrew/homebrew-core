class Dumpling < Formula
  desc "Creating SQL dump from a MySQL-compatible database"
  homepage "https://github.com/pingcap/tidb"
  url "https://github.com/pingcap/tidb/archive/refs/tags/v26.9.0.tar.gz"
  sha256 "6af4b5023aad1f1f19c2219eb0b3980b75871e2213761b23d100af34f111e7b1"
  license "Apache-2.0"
  head "https://github.com/pingcap/tidb.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a362d4e563ca71f9df49ac0fb3f787ce6ceec9b1862540d968bc02a7f37d19eb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f41e1c0527e5eb71a6df118eb9c4298e41d75842a92be2aac663356588f4a433"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "96f40c8d5dd0f2db93bc5180c1c4638ffec23129667adf3a28624f77cd4fa6cb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3429ccaca5d62c63c0814bd3f4e139b901d457b9cc09dc15373289d29262d39c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "377a22fc9c6fc909551daaa77d4209ffba47946a84bf25a95767a9e950fb52b9"
    sha256 cellar: :any,                 x86_64_linux:      "9355d99d8bd9683da4dc91e4024fb08a70950f8ea81e7e341ac47329cf55f7c1"
  end

  # TODO: unpin go@1.26 when dumpling supports go 1.27
  # ref: https://github.com/pingcap/tidb/issues/70069
  depends_on "go@1.26" => :build

  deny_network_access!

  def go = dep("go").to_formula

  def fetch
    system "go", "mod", "download"
  end

  def install
    project = "github.com/pingcap/tidb/dumpling"
    ldflags = %W[
      -X #{project}/cli.ReleaseVersion=#{version}
      -X #{project}/cli.BuildTimestamp=#{time.iso8601}
      -X #{project}/cli.GitHash=#{tap.user}
      -X #{project}/cli.GitBranch=#{version}
      -X #{project}/cli.GoVersion=go#{go.version}
    ]

    system "go", "build", *std_go_args(ldflags:), "./dumpling/cmd/dumpling"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dumpling --version 2>&1")

    output = shell_output("#{bin}/dumpling --host does-not-exist.invalid --port 1 --database db 2>&1", 1)
    assert_match "create dumper failed", output
  end
end
