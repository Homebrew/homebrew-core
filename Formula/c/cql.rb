class Cql < Formula
  desc "Decentralized SQL database with blockchain features"
  homepage "https://covenantsql.io"
  url "https://github.com/CovenantSQL/CovenantSQL/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "ba29ce968c5e64ff189bb35ffcc3889d9f8311a8f43d269a0efb4155a9c25041"
  license "Apache-2.0"
  head "https://github.com/CovenantSQL/CovenantSQL.git", branch: "develop"

  bottle do
    manifest_sha256 "348ef8e2647df8a9b24d337ba1f7dd9ddf81effc7300156cb08018c86c993089"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9b1b7c614dfda0c4a5285ec6ce6656cf17e88595cc438b39ebd3c94dce5cb4a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73fc3fc21962bd1970ae09e6479e2da757660a592fc484c3ddca59d29d4b0415"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2a40b9012c834f1009b4a44d556873fdb8890889c8a94c913e21c8856ca78c61"
    sha256 cellar: :any,                 arm64_linux:       "74f2952d70ae81c526722ce33eac9c19cb803cfb82ba8c2455a0619163c13275"
    sha256 cellar: :any,                 x86_64_linux:      "475d278a60e18805276d4d20b4a597fcd24c30fc050cc5e3a8c8e5feffeba0ae"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"

    ldflags = %W[
      -X main.version=v#{version}
      -X github.com/CovenantSQL/CovenantSQL/conf.RoleTag=C
      -X github.com/CovenantSQL/CovenantSQL/utils/log.SimpleLog=Y
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "sqlite_omit_load_extension"), "./cmd/cql"

    bash_completion.install "bin/completion/cql-completion.bash"
    zsh_completion.install "bin/completion/_cql"
  end

  test do
    testconf = testpath/"confgen"
    system bin/"cql", "generate", testconf
    assert_path_exists testconf/"private.key"
    assert_path_exists testconf/"config.yaml"
  end
end
