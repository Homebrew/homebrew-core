class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.0.4/pup_3.0.4_source.tar.gz"
  sha256 "fd7c90209946b63c5c9e28c94ce4b8dc642c46083581c8584e6e3e309f4bfaac"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "02a0d346ad3e2ee15e85f2bb5dd05d8db3fde88db9b11c5d56d825641821822c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e120ab57596218a35d2b3978b42ef9b129ad36e2dbd2e4930a34a2adf19a5456"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7fca1c5637cf1e71e5b189db19d20761c88f69228e745fcfadda1e364fa67c43"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1e72f3e5c1e659aab19af6f675539b801da3b4b1f6b8e32a181aa5641e719e0f"
    sha256 cellar: :any,                 arm64_linux:       "83e5821a2bbf2370eb4d6db95ce25856612fc00816feede6a96035b2fbf8aaec"
    sha256 cellar: :any,                 x86_64_linux:      "7155c0efe457203f2c0dceef66401ffcb6a6651c4161277153544c3aa4f29a12"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"pup", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pup --version")
    assert_match "Use pup CLI or generate code", shell_output("#{bin}/pup skills list")
  end
end
