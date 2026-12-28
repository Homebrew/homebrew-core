class Bkmr < Formula
  desc "Unified CLI Tool for Bookmark, Snippet, and Knowledge Management"
  homepage "https://github.com/sysid/bkmr"
  url "https://github.com/sysid/bkmr/archive/refs/tags/v8.14.0.tar.gz"
  sha256 "3c206318d36a9ae466148088232d225b9d9898a08be7767d1c43011757e9671d"
  license "BSD-3-Clause"
  head "https://github.com/sysid/bkmr.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "66300dd5bbd97918c8cea2b7dc33c208ffeb1f60dd005222c703056ee556e2da"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93f022d43425a501f9100ecc1112da99f288b92075670db2421198aa8334fe0f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f7133f5eaa831f243913eff7bac7cd21cea3f068db7e636830260bbc8245b622"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "031f78aef51eb9b5a3146364366fc69669bc2605f8e6217c623753f9da4837f3"
    sha256 cellar: :any,                 arm64_linux:       "a5b18542c9346192f7f44a4a0802230b8b2aad88655b61840eff2ee31c332e25"
    sha256 cellar: :any,                 x86_64_linux:      "1b0829a9e534a1e463d89e2abe3c00c34cf0a467b752bfc6c89d87d37709b34e"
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
