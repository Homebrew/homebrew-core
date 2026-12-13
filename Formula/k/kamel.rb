class Kamel < Formula
  desc "Apache Camel K CLI"
  homepage "https://camel.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=camel/camel-k/2.12.0/camel-k-sources-2.12.0.tar.gz"
  mirror "https://archive.apache.org/dist/camel/camel-k/2.12.0/camel-k-sources-2.12.0.tar.gz"
  sha256 "15a2afeac03b7bc7422e14170b0f68da51c9dba906c1d9708683366681118d99"
  license "Apache-2.0"
  head "https://github.com/apache/camel-k.git", branch: "main"

  bottle do
    manifest_sha256 "ac5316cb0de4b4ce55123c3a0a38b099ded9c1fd1d56c29a4d8e29a2465f09c7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "29e31b553489c5be6c3ab215943c441a627152301f176f0ae32f47d555bcb6ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8b48018eaecf0732f8811c8e34d4d9f14f1559b783c03a0dfebfcb376094e5f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9eff2498f1f4a3dff3116f0caa05ecede10ed6df2817afb23aa760b2dd0c1f28"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c5fa8cf028d0ac713cf5985bec170a847290b3583012a747686c17a05f8c99bc"
    sha256 cellar: :any,                 x86_64_linux:      "c45532c9d03296d5f9b734d58fe1b30eefe3549ce000594bedbfd7b2d1e0fd28"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/apache/camel-k/v#{version.major}/pkg/util/defaults.GitCommit=#{tap.user}-#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/kamel"
  end

  test do
    run_output = shell_output("#{bin}/kamel 2>&1")
    assert_match "Apache Camel K is a lightweight", run_output

    help_output = shell_output("echo $(#{bin}/kamel help 2>&1)")
    assert_match "kamel [command] --help", help_output.chomp

    version_output = shell_output("echo $(#{bin}/kamel version 2>&1)")
    assert_match version.to_s, version_output

    reset_output = shell_output("echo $(#{bin}/kamel reset 2>&1)")
    assert_match "Error: cannot get command client: invalid configuration", reset_output

    rebuild_output = shell_output("echo $(#{bin}/kamel rebuild 2>&1)")
    assert_match "Error: cannot get command client: invalid configuration", rebuild_output

    reset_output = shell_output("echo $(#{bin}/kamel reset 2>&1)")
    assert_match "Error: cannot get command client: invalid configuration", reset_output
  end
end
