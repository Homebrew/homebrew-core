class Bkmr < Formula
  desc "Unified CLI Tool for Bookmark, Snippet, and Knowledge Management"
  homepage "https://github.com/sysid/bkmr"
  url "https://github.com/sysid/bkmr/archive/refs/tags/v8.11.1.tar.gz"
  sha256 "1432b6443ca96bb17befc847663b5916ff6e611b8530f09cec7e95a3eac7cb3f"
  license "BSD-3-Clause"
  head "https://github.com/sysid/bkmr.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ccbba47bf55bfb7d0e531b0dcee9e77c6e9a84d5d63571671c39777b80f73f7c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fa523c8afa254ec3fabf6f11a20b140cccee01e667e6428a89bfab7fb09f6892"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "303bd2421b1ae759fd71b9b63bfc9dad7a9579a5ed710d6d4661b0e1b20b8006"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c143800165b4bb8e39048ce46b2314a682f0dd9b51cb973f32f9b59e304e4c81"
    sha256 cellar: :any,                 arm64_linux:       "4ecb54a24c22e9e46507efdc2f1343229a1a592cc3d098060cb0bd3a63e53977"
    sha256 cellar: :any,                 x86_64_linux:      "e044da981bb3645654178bc00b7b6150a315a2279505ef61e9bc34ac687db406"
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
