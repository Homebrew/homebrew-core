class Godns < Formula
  desc "Dynamic DNS client with multiple providers support"
  homepage "https://github.com/TimothyYe/godns"
  url "https://github.com/TimothyYe/godns/archive/refs/tags/v3.4.8.tar.gz"
  sha256 "a24bbc944d8f328b28ee83e6e61571eaae1150292f04fe4ccffb4be97fbec3d7"
  license "Apache-2.0"
  head "https://github.com/TimothyYe/godns.git", branch: "master"

  bottle do
    manifest_sha256 "de001e6f00da36e04fde83df3a5fdb23b5e9b8aa98fe256721cfb23335135614"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe03868f2cf5b42f55a442346631e1c5adf5bdc05448121c293b7cd6d967d0de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe03868f2cf5b42f55a442346631e1c5adf5bdc05448121c293b7cd6d967d0de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe03868f2cf5b42f55a442346631e1c5adf5bdc05448121c293b7cd6d967d0de"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "488f2caf7f7492ef1d529ca4a4a07e865dc69d6ef0ced65dff84c2fc9d06633c"
    sha256 cellar: :any,                 x86_64_linux:      "380c79046c5a2ba62448eaa016dcefd50ea748718372d91a73c6ec7ab5324421"
  end

  depends_on "go" => :build

  resource "web" do
    url "https://github.com/TimothyYe/godns/releases/download/v3.4.8/godns-web-v3.4.8.zip"
    sha256 "5923a81f15ead1a8d305182570af5f84c4d1ae8eceac2714f861e90a82dc0549"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    resource("web").stage(buildpath/"internal/server/out")
    system "go", "build", *std_go_args(ldflags: "-X main.Version=v#{version}"), "./cmd/godns"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/godns -h")

    (testpath/"config.json").write "{}"
    output = shell_output("#{bin}/godns -c #{testpath}/config.json 2>&1", 1)
    assert_match "Invalid settings", output
  end
end
