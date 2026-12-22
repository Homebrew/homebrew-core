class Bkmr < Formula
  desc "Unified CLI Tool for Bookmark, Snippet, and Knowledge Management"
  homepage "https://github.com/sysid/bkmr"
  url "https://github.com/sysid/bkmr/archive/refs/tags/v8.13.0.tar.gz"
  sha256 "f8e3b865edbf11a88f4416ad8349cbea0aa011afb59d0371aa4dcb757847cd57"
  license "BSD-3-Clause"
  head "https://github.com/sysid/bkmr.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3fc354591709f7c9940795a47565f5a2ad37d71cf664a1d293d0b4b0df639d15"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3eb9dd08758944292ad335d190ea4ae242c07ec7cb69c29d5e49ffa7c491f9bc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a138259896e4f40f7be4ed1a6f52e06cebc9d2e52583ef8c96a4c3a03452c0c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "15aedbfa2dd544e69c49cdafc85d80f32ab7dc952a2fe6048938e64a89b42f2d"
    sha256 cellar: :any,                 arm64_linux:       "e7037b31757658ee3ae806a621a9ed2dad5f435df7b0ddadd7f444d793edc03e"
    sha256 cellar: :any,                 x86_64_linux:      "09fb7435ed80fcd371d541c2f42f85320f457dcc852ec5e486652e3c2df52326"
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
