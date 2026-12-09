class Sui < Formula
  desc "Next-generation smart contract platform powered by the Move programming language"
  homepage "https://sui.io"
  url "https://github.com/MystenLabs/sui/archive/refs/tags/testnet-v1.86.0.tar.gz"
  sha256 "ab7c1fc7774d2993d87e1369e1ca4c50e9cc33b946032d5248ad86d5555fe44b"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^testnet[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ac4dbe169ce35a3304dae1c69a6fbcef490bb641b82a44fbf7cdab33243a3702"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ce74fd71e595de4391043ba09c692a99c19687b8208d34bf80c72e740053323d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f012e75951f1bcef5feca9f9f787d72be36abfcc2c73876f29d15422379bc97d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9812736c8503bacf5d54f23e280ce62903dce34cb8cfbd0bd8f59d509eb312b9"
    sha256 cellar: :any,                 arm64_linux:       "0ca8bcb8a1fa9ec1dc1f11087f40a90b0f3cbac4e5ea3de34be08881b17fc6f6"
    sha256 cellar: :any,                 x86_64_linux:      "0325d528ef9fdd7a93cba978fa28eacad0cf6d52cfecfca5d09d808ea9696305"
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
