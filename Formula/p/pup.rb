class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.3.0/pup_3.3.0_source.tar.gz"
  sha256 "d686852c1534d4d9c93583e39277fb02ee06b9449fbe884912ad29d6b9974959"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "42c442ce7d89912265022ea0fc442346e046011ce4816ad6291c95aaeb8c6b8f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6785b02977297e6fb87bd966777e50b06f8cd1708d4f845a88cb3867a6efa517"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea9c3e9384dc79c0c14fe9334e4900a9fff6f14f0f5cd66306f313c7d265a750"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2106961e74297ffa2b9ee938eb7e114e4e9b3069d4e40378900eeba1a11724ae"
    sha256 cellar: :any,                 arm64_linux:       "049f0253a510131e37a038e02500636fa3d4dc83a45115f397a9656b877fd390"
    sha256 cellar: :any,                 x86_64_linux:      "87aec5fbd86093b0bbe92bd0d5ec9142f5c4bf8af8e8c6afdb0078bd197b11ee"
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
