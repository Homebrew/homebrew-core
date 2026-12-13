class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.31.2.tar.gz"
  sha256 "ae9b57b6b5e2f7c1ca9981d428c51fb5f65cb4861727128a803e28dcb53eb10f"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "26eb846998bc7ce7719b890509aecef8a722fda39e6a3b8dd011de27c9f19191"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37b75f6d54518b19c485177e605db5ea509adf5526fd57a9a48c9256d3926482"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "39553960ddc1e14198a1b11a8b835ed67fe9907fefe9919e9e05b1f0fb075f0e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3a056d68ff30106c36651c09ced4cf02288788f42d5783cb2a7076e946b133d"
    sha256 cellar: :any,                 arm64_linux:       "1aa7fa505f99c4f1f76921984d61bfc47b345f4f7b224203e327409e3bea8b45"
    sha256 cellar: :any,                 x86_64_linux:      "864c7357575c4476e2dde2c94c19944fce696b1bca99552df33a8cb2ae158ada"
  end

  depends_on "cmake" => :build # For the vendored BoringSSL library
  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # For libclang, used by the boring-sys crate

  # `test do` binds a local port
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/meow-app")
    system "cargo", "install", *std_cargo_args(path: "crates/meow-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/meow --version")
    assert_match version.to_s, shell_output("#{bin}/meow-cli --version")

    (testpath/"config.yaml").write <<~YAML
      mixed-port: #{free_port}
      mode: rule
      rules:
        - MATCH,DIRECT
    YAML
    system bin/"meow", "-f", testpath/"config.yaml", "-t"
  end
end
