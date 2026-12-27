class Ada < Formula
  desc "Headless coding agent for editors, shells and CI"
  homepage "https://ada.agi.li/"
  url "https://github.com/miantiao-me/ada/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "a36e42422c305484c7e96f9141bcb783288bb674af3ef4788a55229fb0084d04"
  license "MIT"
  head "https://github.com/miantiao-me/ada.git", branch: "master"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "prepare"
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X github.com/miantiao-me/ada/src.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "-modfile=build/ada.mod", "./cmd/ada"
  end

  test do
    ENV["ADA_OFFLINE"] = "1"
    request = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":2}}
    JSON
    result = JSON.parse(pipe_output("#{bin}/ada acp", request, 0)).fetch("result")
    assert_equal 2, result.fetch("protocolVersion")
    assert_equal version.to_s, result.dig("info", "version")
  end
end
