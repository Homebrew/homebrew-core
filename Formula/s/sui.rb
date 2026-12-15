class Sui < Formula
  desc "Next-generation smart contract platform powered by the Move programming language"
  homepage "https://sui.io"
  url "https://github.com/MystenLabs/sui/archive/refs/tags/testnet-v1.86.1.tar.gz"
  sha256 "6f4d4ae250679a22d57378ba2364169c1ed49a8f79fda73804bcc32a08dcf7d4"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^testnet[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3d35ccfd77de275da1074073d12fbed90ab1155beda4b6c514eb1b8ebb4b9241"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "104181ef147e35047ead5eed0d036d0aa85b6f85580470040eb0e6daf44b29af"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82e2000c48a86eb7bc92d14ccab0f531061b29eda8d1457053e2b8bcd5a08f32"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03dc6ca0f75870b55815d8cdba1f23ab3153cb47537c8ff54bc9f392e1dd1137"
    sha256 cellar: :any,                 arm64_linux:       "6d2da6249bb677251783f03d97adb6c09f8c16f8bd365888e9195169ef4cf18e"
    sha256 cellar: :any,                 x86_64_linux:      "b39458e898ef142c7d3b986a0da92b2f5bccc06b50201c68a048d6348b73e7fd"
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
