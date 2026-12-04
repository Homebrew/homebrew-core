class Dblab < Formula
  desc "Database client every command-line junkie deserves"
  homepage "https://dblab.app/"
  url "https://github.com/danvergara/dblab/archive/refs/tags/v0.55.3.tar.gz"
  sha256 "525bbfa80bf3a19584bb3850ba1cbd6ab13c89a3e893b3f760e04b9e5ee385ba"
  license "MIT"
  head "https://github.com/danvergara/dblab.git", branch: "main"

  bottle do
    manifest_sha256 "874230a9c95622ed7039bacaf2f3de70a98be91e9e5480921e25a6549bafcaf9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "74c31d2dbd84b05df21f4c6bd41c22d6bb7a893bf0ecf239c74e010deb244662"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74c31d2dbd84b05df21f4c6bd41c22d6bb7a893bf0ecf239c74e010deb244662"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "74c31d2dbd84b05df21f4c6bd41c22d6bb7a893bf0ecf239c74e010deb244662"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f29a4d576ca1d62dec7ea54bcd66fa977d9031b6affeed0e55488581221927f6"
    sha256 cellar: :any,                 x86_64_linux:      "134fa2d36138e7fdc96cd242d16ebb4a939dfc273443ed86b641b2aaa72bb9a1"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"dblab", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dblab --version")

    output = shell_output("#{bin}/dblab --url mysql://user:password@tcp\\(localhost:3306\\)/db 2>&1", 1)
    assert_match "connect: connection refused", output
  end
end
