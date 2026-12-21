class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.2.8/pup_3.2.8_source.tar.gz"
  sha256 "92df158bb9caf79d7b06e649774ca4a182ea2e10f03f312f359e4716e66161a7"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "35954b9186004664f5302563be9456cd6319c72d2c638e1712999deeb4c12eae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8abcb308bc7303cec6956656fdad0dc87da512a53b988d6108efe06417794cc7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c29d6fd6010d5a14422a574d1fa3d672d7669318a02f62429a929e176342fef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3d802eda609ae4bcfce4ecabae7e707bd20438ddc549ccb52f5bc8aec81bea4e"
    sha256 cellar: :any,                 arm64_linux:       "1e379e2f692e8046486f6ec3f7250dc14efa2fa3a2c0c3dd5adbf8415089dfab"
    sha256 cellar: :any,                 x86_64_linux:      "5b8f0ccc996e70c248d1d5d0d5c4528aa875fe2159a724a88cf8d45bbf75b98e"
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
