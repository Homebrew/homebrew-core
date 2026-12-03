class Moon < Formula
  desc "Task runner and repo management tool for the web ecosystem, written in Rust"
  homepage "https://moonrepo.dev/moon"
  license "MIT"
  head "https://github.com/moonrepo/moon.git", branch: "master"

  stable do
    url "https://github.com/moonrepo/moon/archive/refs/tags/v2.6.8.tar.gz"
    sha256 "ca8d1d03c3b607f7ae29bfb71253874b0911230586f0b017819f2f61d2d911ed"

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
    manifest_sha256 "f1dd2bb90357b1750fff0efb52c8e9e0991e27c8c6f127fa39beb7754d6356f6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "254ae72168479a890d6706738ff4be3db2b0767d778c4aed22597d1a340fc15c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "916bf6aa6dfaca0e075b875f421e9931b533e51c2ef84f73df73b0cb9439d70d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ada398484a24ba9b7bfcd8cbf76d4191c7a1c75b18838eb3509fdf04786a20aa"
    sha256 cellar: :any,                 arm64_linux:       "1e48e4adcb1c00c3db805ed9bb388e042cab21056090ccf4f862ed29481cf32d"
    sha256 cellar: :any,                 x86_64_linux:      "b7c4c709ce2357565e83dd242f1dc390b166590e60f5fa42d38ddd8b157725b3"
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
