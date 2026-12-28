class Nono < Formula
  desc "Capability-based sandbox shell for AI agents with OS-enforced isolation"
  homepage "https://nono.sh"
  url "https://github.com/nolabs-ai/nono/archive/refs/tags/v0.84.0.tar.gz"
  sha256 "a5fa86cc635105adec472b42f1921b9d9300af80a955c8ef5edd164193d7d24f"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "601910b40a489e46db2065ed9a1c80b8db7c815b9def27115b5ab7df7b1621d4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "84bc12b0f0ad3443addb10a37d17279b28772f84ba245712ad416732c57c37df"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d36b354af411fc80d149b18a74b866fcd83ba9207ad8a098119600509b39887"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c39718ae5b33f16853eb5b69dab0f1321e17592d808b341e6df36961a38d8601"
    sha256 cellar: :any,                 arm64_linux:       "205ef8f2863274e58e7b0d257c56e8f055fbf3e799d43aad771fe914c209265b"
    sha256 cellar: :any,                 x86_64_linux:      "c8be10a104fdf7eb13d66ce96905a5b9d73933a867935ebc3fb8c460e1755002"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/nono-cli")
    generate_completions_from_executable(bin/"nono", "completion", "--silent")
  end

  test do
    ENV["NONO_NO_UPDATE_CHECK"] = "1"

    assert_match version.to_s, shell_output("#{bin}/nono --version")

    other_dir = testpath/"other"
    other_file = other_dir/"allowed.txt"
    other_dir.mkpath
    other_file.write("nono")

    output = shell_output("#{bin}/nono --silent why --json --path #{other_file} --op write --allow #{other_dir}")
    assert_match "\"status\": \"allowed\"", output
    assert_match "\"reason\": \"granted_path\"", output
  end
end
