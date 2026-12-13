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
    manifest_sha256 "d5048aaec6d9c5d179395fdee0387aa700c8dd466df76d3796e26ad683294d8c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2f63211b361d0512b44b755b129c78a4b5af44c80bccb50631da30a2f40ab25f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "22d0f8b5ab672cbfc94899ab717245ec0da63f39624bc8ceb25be2cbedb8be74"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7a9b2bbd0577c5931ad488c3de5f6c95bb7a64e21478a66e970ca331f24a76ac"
    sha256 cellar: :any,                 arm64_linux:       "284afa8924ae80e5dae0ce18536375e803d357b954b2e35c0aaeebd7a3194976"
    sha256 cellar: :any,                 x86_64_linux:      "aac647775652ebb1e835b8bf2ecf7ee2536049a9f6d3944e22d9ff947a08109b"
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
