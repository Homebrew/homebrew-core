class Bkmr < Formula
  desc "Unified CLI Tool for Bookmark, Snippet, and Knowledge Management"
  homepage "https://github.com/sysid/bkmr"
  url "https://github.com/sysid/bkmr/archive/refs/tags/v8.11.4.tar.gz"
  sha256 "f5d3af5558531e5de8f7c100ab14f75e340315553774ee5ef9e2161de4a4e2da"
  license "BSD-3-Clause"
  head "https://github.com/sysid/bkmr.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "41614ad851f20f4cc697a118ff5f9aee5eea0009795746fb481a491d48138610"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e5bc356522a8a7cdac0a43448ae6dfdb78c5761e115bd31782c8bc071083a38"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c016f9f85166da8cd8e75fd4c7f9be8b7ea5d2dd97f57528945fdc8c4fdf71e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2227fa6b99854d0aa799a807c666fa9b4868961681d80236a9f4813a12f5441e"
    sha256 cellar: :any,                 arm64_linux:       "58e0c8a22e508db84d3da82a5b65c191463186dccaa243d684493ec93af91834"
    sha256 cellar: :any,                 x86_64_linux:      "49b42948b8bad36e54b914224b95b0818b8baa4ceed39650129fb0bd723e8dca"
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
