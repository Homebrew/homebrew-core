class Azurehound < Formula
  desc "Azure Data Exporter for BloodHound"
  homepage "https://github.com/SpecterOps/AzureHound"
  url "https://github.com/SpecterOps/AzureHound/archive/refs/tags/v3.1.4.tar.gz"
  sha256 "2d584bd094cbbace984076bebb1cdc1949a00702fad23c6f9bb8c2a4526e51b5"
  license "GPL-3.0-or-later"
  head "https://github.com/SpecterOps/AzureHound.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1f70af1afe9acb028275905f0c4514d8aada983f26a2669ed8bf236147bc15e8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dfabffc512923820a6a00526021e33c2be79f80dab8d2b1d8b3f14196ad961f4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dfabffc512923820a6a00526021e33c2be79f80dab8d2b1d8b3f14196ad961f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dfabffc512923820a6a00526021e33c2be79f80dab8d2b1d8b3f14196ad961f4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "27eedb0e4031c8aebac2ae421c605f1a85cf1da88758b658154bdc44f08d63a3"
    sha256 cellar: :any,                 x86_64_linux:      "d47c683f729a14f2d902fda95a1a8306b4e816d08a9babd278cec292944b965d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/SpecterOps/AzureHound/v2/constants.Version=#{version}")

    generate_completions_from_executable(bin/"azurehound", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/azurehound --version")

    assert_match "No configuration file", shell_output("#{bin}/azurehound list 2>&1", 1)
  end
end
