class Bkmr < Formula
  desc "Unified CLI Tool for Bookmark, Snippet, and Knowledge Management"
  homepage "https://github.com/sysid/bkmr"
  url "https://github.com/sysid/bkmr/archive/refs/tags/v8.12.0.tar.gz"
  sha256 "85ba1a3491df8b04b1d61627f84fb207e08138db6d95ef0a9517d4ef0608e1f2"
  license "BSD-3-Clause"
  head "https://github.com/sysid/bkmr.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2e15dbf7c0c83ee2864994ad4d0fbb006f36515d118171f5e0235233558131df"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f28d917ad1f2985af5837afc4f2858582cd02e53d509f7addf0e486aacecedd6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8319ab531944f981f2839b7b60c9f5dfa06dcdc636e3c9920eb8467d7562907"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4d4f947f5dc1e04459fe6557ae15f5b48b749b6724738a2c0bb84622b8c20371"
    sha256 cellar: :any,                 arm64_linux:       "1ed4511c970d9a840cade7b3c556848d3d49f1df5e52ebb3c4d3e0f248ea61a6"
    sha256 cellar: :any,                 x86_64_linux:      "0d5f30aa43a0fc1f2d15535a5f42a997432c53b27c690f309e0feddda285c191"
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
