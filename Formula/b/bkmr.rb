class Bkmr < Formula
  desc "Unified CLI Tool for Bookmark, Snippet, and Knowledge Management"
  homepage "https://github.com/sysid/bkmr"
  url "https://github.com/sysid/bkmr/archive/refs/tags/v8.14.1.tar.gz"
  sha256 "0b05aa7896948e4df47750d929770e732e2bdb833c50b66ef9c63ba29f566383"
  license "BSD-3-Clause"
  head "https://github.com/sysid/bkmr.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6a37373dd59806d3437c7d9a9cccf4977a14f3f5479b168a612b1bb8dae79b11"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "076e5304574e091db0a4bcdedf27303396c920c1dccd32490586dac7d2aa16e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a7bd741c3847f7f89ee5a41037dce8ef64ed8554aa4a9d9a93414334b8328a92"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "553b961081168b3f32b820660eae877e9954c3aabe0edd6e8ee5902964101dd9"
    sha256 cellar: :any,                 arm64_linux:       "de8782aca473fc1d6684f346d8bb6e86333937fb3ecc82589898d6bcf6321b38"
    sha256 cellar: :any,                 x86_64_linux:      "3efacc8a4fadae2d963ff8a054ff5d853594c8cfc05ade2eb624d80c0c88ffbe"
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
