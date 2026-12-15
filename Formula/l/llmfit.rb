class Llmfit < Formula
  desc "Find what models run on your hardware"
  homepage "https://github.com/AlexsJones/llmfit"
  url "https://static.crates.io/crates/llmfit/llmfit-1.1.25.crate"
  sha256 "041395cf73615f8c4df2546e508604cb2da109e70f0c828dc7292fe47a582a7b"
  license "MIT"
  head "https://github.com/AlexsJones/llmfit.git", branch: "main"

  bottle do
    manifest_sha256 "e4fbac37e09b911fbba27a3a27c22e60bc99518cf2d40123e3e86dcaf4bc4df4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b3a5c773eeeb155c6a0ad1877a081c0b9c171b12122a553f2eb91d36fb422d3f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c594d5a2666f3f5ba69732dc8865bba55d2e5e877774850d231c508e0c5b8a4e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "db8100356fece07f3b4269df3ff7d822c11250f3ab62f7b7eec2e4cb4d82f71f"
    sha256 cellar: :any,                 arm64_linux:       "18890024cc9735d9b038d1d9d3818926dced6107237812ea438493fadb0b89bc"
    sha256 cellar: :any,                 x86_64_linux:      "8eb4908878400113178851cb872a998813ae01a117b1af814cbafdc2da779616"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/llmfit --version")
    assert_match(/Found \d+ model\(s\)/i, shell_output("#{bin}/llmfit search llama"))
  end
end
