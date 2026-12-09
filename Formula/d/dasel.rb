class Dasel < Formula
  desc "JSON, YAML, TOML, XML, and CSV query and modification tool"
  homepage "https://daseldocs.tomwright.me"
  url "https://github.com/TomWright/dasel/archive/refs/tags/v3.12.0.tar.gz"
  sha256 "1564a6a5b7c8c83a25ba9b54a6f2785de9f082f8e3e56beb581dfbb1573fc63a"
  license "MIT"
  head "https://github.com/TomWright/dasel.git", branch: "master"

  bottle do
    manifest_sha256 "d343889ea2a62031bd589843963863e71eb2d335ff18de91ab75bb8425444bab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a564f91ca632965d1c0a613c5cb03a1380c7b0c8ae96cfc0d235ad8d63a8ad13"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a564f91ca632965d1c0a613c5cb03a1380c7b0c8ae96cfc0d235ad8d63a8ad13"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a564f91ca632965d1c0a613c5cb03a1380c7b0c8ae96cfc0d235ad8d63a8ad13"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4547e9809fe00114d4a4fe8869328354f620ea2256e4957e6fdede084be96fc1"
    sha256 cellar: :any,                 x86_64_linux:      "79e108514944042e250856aa60a3411a8e22ccedf0bb5a43daa0310f9e31c73d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/tomwright/dasel/v#{version.major}/internal.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/dasel"

    generate_completions_from_executable(bin/"dasel", "completion", shells: [:bash, :zsh, :fish, :pwsh])

    (man1/"dasel.1").write Utils.safe_popen_read(bin/"dasel", "man")
  end

  test do
    assert_equal "\"Tom\"", pipe_output("#{bin}/dasel -i json 'name'", '{"name": "Tom"}', 0).chomp
    assert_match version.to_s, shell_output("#{bin}/dasel version")
  end
end
