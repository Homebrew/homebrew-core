class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v2.7.4/pup_2.7.4_source.tar.gz"
  sha256 "28622a75ddf70d2b47488902be24a161f8bf8133d91855752c4eb93ff9437e0f"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "258c39bcb5f6b9a7365699e4b10955ed07e84475feb99e980e8aa7549687fcde"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2613e1309f5bc41a69dbfc85cd5cbdd1aeb0dff9c23a7c048144a3a1f52668ad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a96a81d972e739bbf66d43eb1e54fa190758cd573110abae844fd84dfb512d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "390421468cb7c01d8805a7ed2430d6cbea09ce31f2fca3eccb932298e43bc184"
    sha256 cellar: :any,                 arm64_linux:       "f7a1a9771961530db86692e9a5ff4625223eeb85bf230e7bfe1a61df197f1cf5"
    sha256 cellar: :any,                 x86_64_linux:      "71f63c4237de4d49eea30e5289f19b7ebd8ee0187c9a5547e4e4600c2ed8ba7d"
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
