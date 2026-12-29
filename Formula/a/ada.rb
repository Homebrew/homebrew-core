class Ada < Formula
  desc "Headless coding agent for editors, shells and CI"
  homepage "https://ada.agi.li/"
  url "https://github.com/miantiao-me/ada/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "a36e42422c305484c7e96f9141bcb783288bb674af3ef4788a55229fb0084d04"
  license "MIT"
  head "https://github.com/miantiao-me/ada.git", branch: "master"

  bottle do
    manifest_sha256 "b00606bebe93e18c513547395c12d03aab88008bd068a73d044f2fc66ed5002f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a41235015dd26a20354689db124281ee3353697744b7ca425c31503ebc9be5a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a41235015dd26a20354689db124281ee3353697744b7ca425c31503ebc9be5a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a41235015dd26a20354689db124281ee3353697744b7ca425c31503ebc9be5a0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1f0387c84bedbbf477713a733e4a9d70569d3a497fd829bed6ce0fb75496a7e7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9cf46e3f852473a016ed3f779640c64b414e7a3811552038c989b21442fd9c1f"
  end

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
