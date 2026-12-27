class Marksman < Formula
  desc "Language Server Protocol for Markdown"
  homepage "https://github.com/artempyanykh/marksman"
  url "https://github.com/artempyanykh/marksman/archive/refs/tags/2026-12-18.tar.gz"
  sha256 "234d1fff8744a552c91bd1de3f4bb7ed06fb01af7e5396e5531e6aae71210c83"
  license "MIT"
  head "https://github.com/artempyanykh/marksman.git", branch: "main"

  bottle do
    manifest_sha256 "6194847d9f2edfb77052dc8e12b7a3192db0360ef143662a0f3db6f280913123"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "865d644385700adfc554861d1eba18070cc6fe12a375e5ecf1c430a45376bedf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1192b34bb0aa51dddc81024d41982de9dc6e2dddf2558c1e304ec4ab7bca6581"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f9d2d17e960ff45ddbb8b2c6f5a1739fe6b2b1cd477b92236dc8fad4cfa5274b"
    sha256 cellar: :any,                 arm64_linux:       "8a5c620e206ddc437d54e13f554254f71c2cfcd64be65d8b23785358c91ecf13"
    sha256 cellar: :any,                 x86_64_linux:      "b34d4848c1ae5e2d770aeee841d4a890511d93c791d4b73ebd27b120f2016a43"
  end

  depends_on "dotnet@10"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "dotnet", "restore", "Marksman/Marksman.fsproj", "--use-current-runtime"
  end

  def install
    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "true"

    dotnet = Formula["dotnet@10"]
    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --no-self-contained
      --output #{libexec}
      --use-current-runtime
      -p:PublishSingleFile=true
      -p:DebugType=embedded
    ]
    args << "-p:VersionString=#{version}" if build.stable?

    system "dotnet", "publish", "Marksman/Marksman.fsproj", *args
    (bin/"marksman").write_env_script libexec/"marksman", DOTNET_ROOT: dotnet.opt_libexec
  end

  test do
    require "open3"

    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "rootUri": null,
          "capabilities": {}
        }
      }
    JSON

    ENV["DOTNET_SYSTEM_GLOBALIZATION_INVARIANT"] = "1"

    Open3.popen3(bin/"marksman", "server") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"

      sleep 3

      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
