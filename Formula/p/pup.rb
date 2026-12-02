class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v2.7.5/pup_2.7.5_source.tar.gz"
  sha256 "9e190df33f6af7213c3ab40fb6fd886f5d0588f83dd89f7b96069d3ad71cc423"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "2e8b9577644f5f6c4172591ad144eab1975ea54b96a490274f232467663fe71d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9cd6f2a22763897fad5293e560e67b547acfbdb62842b56f76c75d7fd844eb1f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8156416679c47f4a91a219bf3ddaeba915be1b89d572ebe72a1b60ad5507f810"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4cc4fd73441a60f6be536bb6e70ebdba7b0fe97a6b5351cd9c6637f974e9471d"
    sha256 cellar: :any,                 arm64_linux:       "463f5058acbf2483d9210208bb8eba5c96440d709c55bdbb42b154caaff6af15"
    sha256 cellar: :any,                 x86_64_linux:      "9f6c48ac966ae6c1404937a2163166377cfec033bac13a5e4074d67a475bb8c8"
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
