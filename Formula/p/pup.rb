class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.2.6/pup_3.2.6_source.tar.gz"
  sha256 "3f848fe8a3a9a198e355ba2c8544e341e1b3868b72985df99f4253f17891d067"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "14b77313a8dd72d0786e842e6cdb035ea6851b89df3b8b863b383986b5770014"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6df48b07933058f8cc64c3fc811cbd64daa9b04d6c4791582e940cb04383b4ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc577108b68e3cf03c390ebabfb7c0a12b7a0c88dd8fe4422e6986441cd63e9b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6830ea4cc113e9f047dfe3d2de509083679d8cdc57780e68cdf6a41f7314ebd"
    sha256 cellar: :any,                 arm64_linux:       "526d663001db3431041190f9a66b7892807964858e30a4d50c02a63f485753fd"
    sha256 cellar: :any,                 x86_64_linux:      "f2cda4b54ec7b3ea5d838098aa51803a8bf15354e7c5107f905f391749b70af6"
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
