class Nuget < Formula
  desc "Package manager for Microsoft development platform including .NET"
  homepage "https://www.nuget.org/"
  url "https://dist.nuget.org/win-x86-commandline/v8.0.1/nuget.exe"
  sha256 "9d5477e6945035f9200391f20e42446590f8eab173a0fef5dd34c00e6f2e67b7"
  license "MIT"

  livecheck do
    url "https://dist.nuget.org/tools.json"
    strategy :json do |json|
      json["nuget.exe"]&.map do |item|
        next if item["stage"] != "ReleasedAndBlessed"

        item["version"]
      end
    end
  end

  bottle do
    manifest_sha256 "ea49448371f007bed266e23e6a7a2a74441b04a3fb2c816248993eecb9f56e90"
    sha256 cellar: :any_skip_relocation, all: "90b65108c10a55d0efdab6f9d285e83dc25744f0c10587861b43b9300906174e"
  end

  depends_on "mono"

  allow_network_access! :test

  def install
    libexec.install "nuget.exe"
    (bin/"nuget").write <<~BASH
      #!/bin/bash
      mono #{libexec}/nuget.exe "$@"
    BASH
  end

  test do
    assert_match "NuGet.Protocol.Core.v3", shell_output("#{bin}/nuget list packageid:NuGet.Protocol.Core.v3")
  end
end
