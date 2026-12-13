class Bkmr < Formula
  desc "Unified CLI Tool for Bookmark, Snippet, and Knowledge Management"
  homepage "https://github.com/sysid/bkmr"
  url "https://github.com/sysid/bkmr/archive/refs/tags/v8.11.3.tar.gz"
  sha256 "b23a9f2b58b0be4a893554cab141b928907c7953d0ff39c6d7aaf541cf414bfe"
  license "BSD-3-Clause"
  head "https://github.com/sysid/bkmr.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6e1e198c3dddef37730195bf2d7165beebb9a15cc07a0f958fad73ba61b0b49d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ce10b9d1bfa5ff1e050c4ba2777a4435c992e08b4f8363db7ce970ec0c6f839a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "deaf1fbde459b7a912996f239eae9d2a3bd45a996f5a5fbe2e19961076e61b15"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "313ae8125c4d953607efc8106906ba5b751b04118a981e44b5185dac32db71b7"
    sha256 cellar: :any,                 arm64_linux:       "738fd7883dd3bbb06baa289166481e34970f6b5a2e21aa9801e875437b5dde5f"
    sha256 cellar: :any,                 x86_64_linux:      "60ebf68c42248c8405bd8a2a9b1ff9c97c99f34cc6b040d20dc56eb74e52b8ff"
  end

  depends_on "rust" => :build
  depends_on "onnxruntime"

  uses_from_macos "python"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "bkmr/Cargo.toml"
  end

  def install
    # Add Homebrew lib to rpath so dlopen("libonnxruntime.dylib") finds it at runtime
    ENV.append_to_rustflags "-C link-args=-Wl,-rpath,#{rpath(target: formula_opt_lib("onnxruntime"))}"

    cd "bkmr" do
      system "cargo", "install", "--no-default-features", *std_cargo_args(features: "system-ort")
    end

    generate_completions_from_executable(bin/"bkmr", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bkmr --version")

    db_url = testpath/"bkmr.db"
    ENV["BKMR_DB_URL"] = db_url
    system bin/"bkmr", "create-db", db_url
    system bin/"bkmr", "add", "https://brew.sh", "homebrew", "--title", "Homebrew", "--no-web", "--no-embed"

    bookmarks = JSON.parse(shell_output("#{bin}/bkmr search --json --np Homebrew"))
    assert_equal ["https://brew.sh"], bookmarks.map { |bookmark| bookmark.fetch("url") }
  end
end
