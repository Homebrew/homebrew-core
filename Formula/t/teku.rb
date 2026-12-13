class Teku < Formula
  desc "Java Implementation of the Ethereum 2.0 Beacon Chain"
  homepage "https://docs.teku.consensys.net/"
  url "https://github.com/ConsenSys/teku.git",
      tag:      "26.11.1",
      revision: "f5d11d6c2c8e8f80f97c2165e52c5ef03a1bb8d5"
  license "Apache-2.0"
  head "https://github.com/ConsenSys/teku.git", branch: "master"

  bottle do
    manifest_sha256 "d941fa86f209a7dc9dc2ebaea829d60622515e68d96acbbbf7791062af27efcb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "827b140c35ac3a436fc02b1ec14b2019ae25dbca10c798f27fe745a22a19988a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "827b140c35ac3a436fc02b1ec14b2019ae25dbca10c798f27fe745a22a19988a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "827b140c35ac3a436fc02b1ec14b2019ae25dbca10c798f27fe745a22a19988a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6c81189adfad2090ebac6f378e784485fa63f0025e6680214078e1089a31ed65"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6c81189adfad2090ebac6f378e784485fa63f0025e6680214078e1089a31ed65"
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
