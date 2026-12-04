class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.0.0/pup_3.0.0_source.tar.gz"
  sha256 "6dc1ef20d4e78bbfd5ac72570d5c0c556c7c1633ddbd6c637df5a420f86bb835"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "bd275001a25a5f2b87beda7d93a67b3a1662be12e677bb313ee7956fff6d1a8f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5c9daf6de83cc5b930dfe72274e222f23a960b16c2c7c2a64ab1bab1a7214734"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1446ff30a096f4469625d8e577236dbc6bbcc0e6667fec02d6250280dd30a19b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d72e2857854a9c55f27bdba2ebe6ac4b662a3e010174d0f3a03d4e7a5e1ee9f"
    sha256 cellar: :any,                 arm64_linux:       "0f8d3dec9a18acc1d956712bfd479a4bc6fbfc27c8c5fbfca0dc3bf28ddd153e"
    sha256 cellar: :any,                 x86_64_linux:      "46bf8275d0b26d27b91f6ea680571d004288733fbb5d978f40aa31e4fcc418f4"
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
