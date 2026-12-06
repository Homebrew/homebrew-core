class Sui < Formula
  desc "Next-generation smart contract platform powered by the Move programming language"
  homepage "https://sui.io"
  url "https://github.com/MystenLabs/sui/archive/refs/tags/testnet-v1.85.3.tar.gz"
  sha256 "36808e131f2df0603a556472455bc7ac7ad8b339d6c9c176280706fc77e42e79"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^testnet[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a26a878d03bccef02b12cd24a79e722b672c1c46c7219d2635a33ac3e3bad500"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "26ab22bc5f4b6a4d2ff9cf4ddadaeed2f0890a2b3bff9c8ae1ca922712202544"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d056279c63c7882ae04538cba2f3f35e92ef1e75a295e7945ff383d144bca82a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2dcc9e2b015f10fc45fc3c3e90b60a0295e17b5d55b3723982965e4e4b7ebe39"
    sha256 cellar: :any,                 arm64_linux:       "354e8998d4e16fe444dbdc2cb11537d21984f33eef43045d78267321297c29fa"
    sha256 cellar: :any,                 x86_64_linux:      "0286708b0a7306aa04231cc264cfad88bb9d1beac6783e4f7854daa71da4160e"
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
