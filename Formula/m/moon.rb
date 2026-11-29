class Moon < Formula
  desc "Task runner and repo management tool for the web ecosystem, written in Rust"
  homepage "https://moonrepo.dev/moon"
  license "MIT"
  head "https://github.com/moonrepo/moon.git", branch: "master"

  stable do
    url "https://github.com/moonrepo/moon/archive/refs/tags/v2.6.7.tar.gz"
    sha256 "9feff287ab1e8f39962b7c14d653ce2cb958a4d6f112d8e17f319eaa361003a2"

    resource "git-url-parse" do
      url "https://static.crates.io/crates/git-url-parse/git-url-parse-0.6.0.crate"
      sha256 "8df306e4dfc91752e89b74c88ee876c8518890600f82255254828f9192dd003c"

      # Use concrete parser output types for Rust 1.100.
      patch do
        url "https://github.com/tjtelan/git-url-parse-rs/commit/0c768bdda9f49199e34d95fba78cadea4cf31f82.patch?full_index=1"
        sha256 "5d86d1dc93c09813622c23b48c1750bfeda976d18d9357853e5270da2a239fba"
        type :unofficial
        resolves "https://github.com/tjtelan/git-url-parse-rs/pull/84"
      end
    end
  end

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "88f33500613650e4cc581d6c199060a732fdab8ee8b57c6886b93ed7bc7be723"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a1ce1bb17643dc348593115733d02f6ad53607f3e791e5293caa38a541ce7d1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c8fed11b492293a160a19f260ebb02ac015e84113c5b40e9c5eead3027fb766"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1209403d87bc64d054dbf9adb18ffcc67d7baebfdbe02e514179c35fdc5343c"
    sha256 cellar: :any,                 arm64_linux:       "edb6ddbcf1761c1b089f7ec57eb17637734560cf1cc9549338685500642493e9"
    sha256 cellar: :any,                 x86_64_linux:      "5978fc5ffe2980ac3354c0db85277d9b7b377243b193594468682cb287c1da93"
  end

  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "openssl@4"
    depends_on "xz"
  end

  deny_network_access!

  def fetch
    if build.stable?
      resource("git-url-parse").stage(buildpath/"git-url-parse")
      (buildpath/"Cargo.toml").append_lines <<~TOML
        [patch.crates-io]
        git-url-parse = { path = "git-url-parse" }
      TOML
      system "cargo", "update", "-p", "git-url-parse", "--precise", resource("git-url-parse").version.to_s
    end

    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"moon", "completions", "--shell")

    bin.each_child do |f|
      basename = f.basename

      (libexec/"bin").install f
      (bin/basename).write_env_script libexec/"bin"/basename, MOON_INSTALL_DIR: opt_prefix/"bin"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/moon --version")

    system bin/"moon", "init", "--minimal", "--yes", "--force"
    assert_path_exists testpath/".moon/workspace.yml"
  end
end
