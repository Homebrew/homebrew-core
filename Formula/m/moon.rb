class Moon < Formula
  desc "Task runner and repo management tool for the web ecosystem, written in Rust"
  homepage "https://moonrepo.dev/moon"
  license "MIT"
  head "https://github.com/moonrepo/moon.git", branch: "master"

  stable do
    url "https://github.com/moonrepo/moon/archive/refs/tags/v2.6.10.tar.gz"
    sha256 "4fcc69744800ba9ac2d0e7cf5a3f1323f386326bf8ec3e33e231215831cc3ba8"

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
    manifest_sha256 "f87fc92739fedc51230446f1425f271edfaf00d17d079ad217e31815ed78518b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dbbf0e6a63d5430c2cc1223ac9f3d249b1bfbbcd392a8a98274a177ebc5c9f22"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b56751404f554e2e925d8c154541537c13a72e42c45949df4454a8db4350f94a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d73413ee66e9642d042706e16b6680b07ccc0d0aa3f62034f6d5881c07c916e"
    sha256 cellar: :any,                 arm64_linux:       "4f05455ac2abf09b04b39f42290011215b644427ef079b0851cf4e414c548bcd"
    sha256 cellar: :any,                 x86_64_linux:      "6d0c2cdf0912cf4166697d89895a69ef993f44d0408274810da00323e03987b3"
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
