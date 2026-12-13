class Chdig < Formula
  desc "Dig into ClickHouse with TUI interface"
  homepage "https://github.com/azat/chdig"
  url "https://github.com/azat/chdig/archive/refs/tags/v26.12.1.tar.gz"
  sha256 "679e243c93dab65410e0c7d284074c3f85d5e12e7c76d80e7a363f10670e4bbc"
  license "MIT"
  head "https://github.com/azat/chdig.git", branch: "main"

  bottle do
    manifest_sha256 "03958992681b690e2ebd584857c9036ab3a2a5f73413555e856995470bf863cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "43553b135fb9e79c461aa974f5c013de4005fec34bec719545ccd44e986f94fb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac80f1f265060da70fe919b96627019ff7c6ef27b5656b26aab25a8a4668362a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "15e8f38d573a2d6bcf31930f030ef783c3331aa83f820beb29966fd48e4ba2c3"
    sha256 cellar: :any,                 arm64_linux:       "49d0f8f5bdf6da2db85297b59636009204046e5220ac16151abf71f02994be6a"
    sha256 cellar: :any,                 x86_64_linux:      "8002895bba858ea8be3c85803ca65b73dac08ba4c84ac855d523e058666f31a8"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"chdig", "--completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chdig --version")

    output = shell_output("#{bin}/chdig --url 255.255.255.255 dictionaries 2>&1", 1)
    assert_match "Error: Cannot connect to ClickHouse", output
  end
end
