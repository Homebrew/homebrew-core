class Sui < Formula
  desc "Next-generation smart contract platform powered by the Move programming language"
  homepage "https://sui.io"
  url "https://github.com/MystenLabs/sui/archive/refs/tags/testnet-v1.85.2.tar.gz"
  sha256 "0361ab40d2fa0db1d596f41e639d2b1d536b1983069137a57be9394cf806756c"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^testnet[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "59213456411fd901d4b729803882c2fafe9b4e60d1586704b1bc051bfbc65822"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "419e74d8a569a4e97a11f40754b13792c1a0ba687f45f35acb36ad747e452ceb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d6330f2b6a265270043e92304052efb6a9f225bb934948fbfca6ce47f44cdb1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "51febcd3389535a0564094b6e10d2f424f44f9eba8f254f52a73793f6a6a56cf"
    sha256 cellar: :any,                 arm64_linux:       "c01fb92aff4fbcc4eee92a5748851667e928232df7ebfd441b9ef287de5d265a"
    sha256 cellar: :any,                 x86_64_linux:      "eb84dd2d7df38d13a0e56d18e88df42dd081ce52d65a333a845bb56b85fb9a1e"
  end

  depends_on "cmake" => :build
  depends_on "libpq" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "llvm" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["GIT_REVISION"] = "homebrew"
    system "cargo", "install", *std_cargo_args(path: "crates/sui", features: "tracing")
    generate_completions_from_executable(bin/"sui", "completion", "--generate", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sui --version")

    ENV["SUI_CONFIG_DIR"] = testpath

    (testpath/"testing.keystore").write <<~JSON
      [
        "AOLe60VN7M+X7H3ZVEdfNt8Zzsj1mDJ7FlAhPFWSen41"
      ]
    JSON
    (testpath/"client.yaml").write <<~YAML
      ---
      keystore:
        File: "#{testpath}/testing.keystore"
      external_keys: ~
      envs: []
      active_env: ~
      active_address: ~
    YAML

    keystore_output = shell_output("#{bin}/sui keytool list")
    assert_match "0xd52f9cae5db1f8ab2cb0ac437cbcdda47900e92ee0a0c06906ffc84e26f999ce", keystore_output
  end
end
