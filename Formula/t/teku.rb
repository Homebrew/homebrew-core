class Teku < Formula
  desc "Java Implementation of the Ethereum 2.0 Beacon Chain"
  homepage "https://docs.teku.consensys.net/"
  url "https://github.com/ConsenSys/teku.git",
      tag:      "26.12.1",
      revision: "a41c092eb1a268debb8564abe23b4a40a0ae05e7"
  license "Apache-2.0"
  head "https://github.com/ConsenSys/teku.git", branch: "master"

  bottle do
    manifest_sha256 "d74d1a350bb2c59d700da2baaaa72e402557ff7236bae832a6f97ca062992e94"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f5f63d041dbc8d8614ffebc0e944c07c25be22ac03281fb32c5bb6e032a0803f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f5f63d041dbc8d8614ffebc0e944c07c25be22ac03281fb32c5bb6e032a0803f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f5f63d041dbc8d8614ffebc0e944c07c25be22ac03281fb32c5bb6e032a0803f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d4b0b02f52bc6399bef76cb54c58c36d43dd387e093f25961728404cf4ffc2af"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d4b0b02f52bc6399bef76cb54c58c36d43dd387e093f25961728404cf4ffc2af"
  end

  depends_on "gradle" => :build
  depends_on "openjdk@25"

  allow_network_access! [:build, :test]

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("25")

    system "gradle", "installDist", "--no-daemon"
    libexec.install Dir["build/install/teku/*"]
    (bin/"teku").write_env_script libexec/"bin/teku", Language::Java.overridable_java_home_env("25")
  end

  test do
    assert_match "teku/", shell_output("#{bin}/teku --version")

    rest_port = free_port
    test_args = %W[
      --network=minimal
      --Xinterop-enabled
      --Xinterop-number-of-validators=8
      --rest-api-enabled
      --rest-api-port=#{rest_port}
      --p2p-enabled=false
      --data-path=#{testpath}
    ]
    spawn bin/"teku", *test_args
    sleep 15

    output = shell_output("curl -sS -XGET http://127.0.0.1:#{rest_port}/eth/v1/node/syncing")
    assert_match "is_syncing", output
  end
end
