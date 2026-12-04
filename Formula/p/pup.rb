class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.0.1/pup_3.0.1_source.tar.gz"
  sha256 "9bc44d215eb4812476e49fc782e7a9636b55c9c6abe535ae22c6e7772a83f6ea"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "a970ef8da81559640547287890d832c24b997a1df43a2ac4d8f9341ddfac81b0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8c54468ee8d8e98c188bc3a50d7b86c4751546f22b16e655adeb79102186f5cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2a0f106b6ce7493a85c71b0eb83a41cc6675ef1a73d24ec6bde8f50bc261ae60"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "10a816d9b715d5c1dd8e6ca696f47019fef6f80ec01c231bc5bf55c66f5420b1"
    sha256 cellar: :any,                 arm64_linux:       "b71b4b0692abc27da9b156b601cddf38d7fe68ded83ee81b9bfe5ed9c554ef70"
    sha256 cellar: :any,                 x86_64_linux:      "13f515d7bd0ef18f21641c55acf76669fa9120f5395d44b74c6fad7da32ee37e"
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
