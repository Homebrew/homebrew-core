class Teku < Formula
  desc "Java Implementation of the Ethereum 2.0 Beacon Chain"
  homepage "https://docs.teku.consensys.net/"
  url "https://github.com/ConsenSys/teku.git",
      tag:      "26.12.0",
      revision: "8b55f25bfb50983ba949e70881c0f7eaae4d3ddc"
  license "Apache-2.0"
  head "https://github.com/ConsenSys/teku.git", branch: "master"

  bottle do
    manifest_sha256 "535eb34f23afac5ae137479a7b8aa472cd6e4d3ecb3ed06f2ef320e12b77ad23"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b6ffb4e424a89ce39b524c45616c3171ddf4566d54d4813d83b3174650df88be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b6ffb4e424a89ce39b524c45616c3171ddf4566d54d4813d83b3174650df88be"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6ffb4e424a89ce39b524c45616c3171ddf4566d54d4813d83b3174650df88be"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "effe98f20dddc20be495d9511dadfb3fc34f3480278b20ebe4fbdcf5a1902896"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "effe98f20dddc20be495d9511dadfb3fc34f3480278b20ebe4fbdcf5a1902896"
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
