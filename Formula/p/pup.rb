class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.4.0/pup_3.4.0_source.tar.gz"
  sha256 "5d4f19c140e495939a920cfaa2ab1d6c95d5005423f86e5b604a0933fc89e0b4"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "2626aa3e5ea4edf3a58531d47b38781e6098b122690a0b55f85bf24e73a0b5bf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eb9cf324e65edebd7d81a3861bff0b392f3c1815eb739eaeb0de109f085d2b04"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1ef043c61be07b04bbc0e3a3a5697cfd8106317ebe502752ab278a44c81d1ef1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "75555295156fa2256f037fcaf18aed2676f9c3287f9cd79b2ec95d4c4117baaf"
    sha256 cellar: :any,                 arm64_linux:       "c70b838f7865c5d4ead9dfb91279349d358cf9a61b140520f09434ed86234e01"
    sha256 cellar: :any,                 x86_64_linux:      "9fb812e0c2229e5c5de66f8f9df25b9280aceb7c056db7dbecd277133eb0d88e"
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
