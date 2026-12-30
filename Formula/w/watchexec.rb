class Watchexec < Formula
  desc "Execute commands when watched files change"
  homepage "https://watchexec.github.io/"
  url "https://github.com/watchexec/watchexec/archive/refs/tags/v2.10.0.tar.gz"
  sha256 "ec634f5d8958e6fbe7010c8ff132a61373840f516bdcf742176cd81577218c51"
  license "Apache-2.0"
  head "https://github.com/watchexec/watchexec.git", branch: "main"

  # The repository has stray tags from the merged `notify` history (e.g. `v4.0.1`),
  # so check GitHub releases instead of Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4b27272efe48210068457797461beda8d6f058407eede69d40660babc2276f4b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "24c38f34c9473fb68b393e98d573a119eb112aa63a88c2ef789ad9ed9e4f5076"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d8b38fb2ce57e1172e10f4f8f5afc04fe9606a5e4e90fe87b9e40c9af595a82"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c25317859e851f404605fb6a55d43a17bbdf325d75dba2ff141bed8ea30518ce"
    sha256 cellar: :any,                 arm64_linux:       "5b0901f435eec58430cb3bad6c161b2057ea3828d5806816e111bf2c2a6f4c70"
    sha256 cellar: :any,                 x86_64_linux:      "5885a25aa180f0135260c16416e781b6ced050d9b02be896af849063db7a3757"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")

    generate_completions_from_executable(bin/"watchexec", shell_parameter_format: "--completions=")
    man1.install "doc/watchexec.1"
  end

  test do
    o = IO.popen("#{bin}/watchexec -1 --postpone -- echo 'saw file change'")
    sleep 15
    touch "test"
    sleep 15
    Process.kill("TERM", o.pid)
    assert_match "saw file change", o.read

    assert_match version.to_s, shell_output("#{bin}/watchexec --version")
  end
end
