class Bkmr < Formula
  desc "Unified CLI Tool for Bookmark, Snippet, and Knowledge Management"
  homepage "https://github.com/sysid/bkmr"
  url "https://github.com/sysid/bkmr/archive/refs/tags/v8.10.1.tar.gz"
  sha256 "1dde97ef2a413690a05eb14137d243a3757b6aeccfe864d23ad8fc5400758c8d"
  license "BSD-3-Clause"
  head "https://github.com/sysid/bkmr.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "083e574f3e4d6b803516e24281cd1f478824ebcd5bbe439bc49d120e68917d2f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e869102a2c6f8b440eb26412e9dbada86fe10e075bc92d9784ab036e90d12c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aaa694aaff1b3139da8cc342d9000673a589d47dc9a4a542376bfc2cd8eaa6e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b70ccab1d53925cc0ab4ed1508a651b22ebab41c2172bffc6da6b068ed2918b0"
    sha256 cellar: :any,                 arm64_linux:       "8a098bb20deef8b6b8a5fd1407756f7b57db72d06e123434e3ac22c37e995a14"
    sha256 cellar: :any,                 x86_64_linux:      "c98d945edec3b944f5108de4e62846cad75fe4d0044ce2e913776f6a4278bf48"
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
