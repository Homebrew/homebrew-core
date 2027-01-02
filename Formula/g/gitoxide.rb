class Gitoxide < Formula
  desc "Idiomatic, lean, fast & safe pure Rust implementation of Git"
  homepage "https://github.com/GitoxideLabs/gitoxide"
  url "https://github.com/GitoxideLabs/gitoxide/archive/refs/tags/v0.63.0.tar.gz"
  sha256 "397ff265b256fd9b0a41e3037c1d1e3c85ecda1fc58dd2ca419106797cd7c98d"
  license "Apache-2.0"
  head "https://github.com/GitoxideLabs/gitoxide.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3b8607b6caa905208795ff85dd8328ee43ead77ee627591c76fa566a15dfd40e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a2c2207f3a214fa64622301d31c8babe12b2929a69e655f792285265bfa0c2b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f4d81cc84261dafecf6d9548e973ce3778451c284daa6dc9e264fd6f67db576e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "08fe8f699801081887f8bb9167e7ac26105737da6201a99a05e94bc33585754a"
    sha256 cellar: :any,                 arm64_linux:       "80910205672b4e19a839dacfc1c7c5f5161876e9d56cee61aeb8632b6f6814c8"
    sha256 cellar: :any,                 x86_64_linux:      "498c75d2f41033a4cb277160d3c00742d598e55ef77e8a6fb3779a13c011d966"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    features = %w[max-control gitoxide-core-blocking-client http-client-curl hashes]
    system "cargo", "install", "--no-default-features", *std_cargo_args(features:)
    generate_completions_from_executable(bin/"gix", "completions", "-s")
    generate_completions_from_executable(bin/"ein", "completions", "-s")
  end

  test do
    assert_match "gix", shell_output("#{bin}/gix --version")
    system "git", "init", "test", "--quiet"
    touch "test/file.txt"
    system "git", "-C", "test", "add", "."
    system "git", "-C", "test", "commit", "--message", "initial commit", "--quiet"
    # the gix test output is to stderr so it's redirected to stderr to match
    assert_match "OK", shell_output("#{bin}/gix --repository test verify 2>&1")
    assert_match "ein", shell_output("#{bin}/ein --version")
    assert_match "./test", shell_output("#{bin}/ein tool find")
  end
end
