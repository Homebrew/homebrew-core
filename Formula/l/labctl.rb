class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.121.tar.gz"
  sha256 "029af2caaefd098b03af9aa1874c31860f4246d678e3ffbb381361aa3393adf5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "32448590f6670a259f709cd6ff6df3b74f06989de4a21d47b32ea759601d82f0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3180e56d03c31bb8539c49be7505c862dc8aa2be8b8860c0ff4b048e6ca84ced"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3180e56d03c31bb8539c49be7505c862dc8aa2be8b8860c0ff4b048e6ca84ced"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3180e56d03c31bb8539c49be7505c862dc8aa2be8b8860c0ff4b048e6ca84ced"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "971617d263fa4c9aabcf11f8695fe1a72d9c705f083ab4da64d7adb1f5628d97"
    sha256 cellar: :any,                 x86_64_linux:      "db244a1463d10b679826ed535de650076480848885ad499b112cf8a478923029"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
