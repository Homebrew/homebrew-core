class Azurehound < Formula
  desc "Azure Data Exporter for BloodHound"
  homepage "https://github.com/SpecterOps/AzureHound"
  url "https://github.com/SpecterOps/AzureHound/archive/refs/tags/v3.1.5.tar.gz"
  sha256 "aa6edfd93acc78a2ec3ea0b26b425af457a24f7bcc6650ed00753fbbdbfeac6d"
  license "GPL-3.0-or-later"
  head "https://github.com/SpecterOps/AzureHound.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5e511c6407cf0ae5b6a913a431d2269bd52693b7f54637e62ef48772d4d68ef0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bbfb7d5407b170bf8efde40fc0d589a2c6eb0c7b50f5d23c9a12b9f66ced6c71"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bbfb7d5407b170bf8efde40fc0d589a2c6eb0c7b50f5d23c9a12b9f66ced6c71"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bbfb7d5407b170bf8efde40fc0d589a2c6eb0c7b50f5d23c9a12b9f66ced6c71"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eb262265c98a506b32b406ac92d5892798c3e8448cdfbb5f882a7b97c7ea15c3"
    sha256 cellar: :any,                 x86_64_linux:      "d2b10983f7d6a61725d59eb07f1c991659c921816541bde5d2152edf3e03c9e0"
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
