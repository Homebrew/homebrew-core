class SemCli < Formula
  desc "Semantic version control CLI with entity-level diffs and blame"
  homepage "https://ataraxy-labs.github.io/sem/"
  url "https://github.com/Ataraxy-Labs/sem/archive/refs/tags/v0.30.1.tar.gz"
  sha256 "6222e5f74b6694c16154f2585b8bd9964010befabf1ee916d55af8a459b31dfe"
  license any_of: ["MIT", "Apache-2.0"]
  revision 1
  head "https://github.com/Ataraxy-Labs/sem.git", branch: "main"

  bottle do
    manifest_sha256 "cf1037b4eb9570c315ce00bc074bc7dad7788bd6ecd380c2f25b8118b9e7e856"
    sha256 cellar: :any, arm64_golden_gate: "890b21bbe2aa3797a609bf64aa7f7b8501fa89daa35da39bf111c0b83fc67dd8"
    sha256 cellar: :any, arm64_tahoe:       "757bfade421817c5e5862c3a7cadb838931e676763c9050610b582730bcfd319"
    sha256 cellar: :any, arm64_sequoia:     "e1882a17095057fe8ce77b4376fe63a31fc70f0d2ee3e57bedad961f8ad2b16b"
    sha256 cellar: :any, arm64_linux:       "2af83868fac4f92950e805ecd5aa352e8c19f9dbbe97e920001f73797fc284dd"
    sha256 cellar: :any, x86_64_linux:      "ddc3d45e42b20a4d49a9d6d832cbc9f9079959617502a275304fffbc695c08b8"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/Ataraxy-Labs/sem/pull/559
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "crates/sem-cli/Cargo.toml"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/sem-cli")
  end

  test do
    assert_match "sem #{version}", shell_output("#{bin}/sem --version")

    (testpath/"hello.py").write <<~PYTHON
      def greet():
          print("hello")
    PYTHON
    system "git", "init"
    system "git", "add", "hello.py"
    system "git", "commit", "-m", "init"

    inreplace "hello.py", "hello", "hello world"
    system "git", "add", "hello.py"
    system "git", "commit", "-m", "update"

    output = shell_output("#{bin}/sem diff --commit HEAD --format json")
    json = JSON.parse(output)
    assert_equal 1, json["changes"].length
    assert_equal "function", json["changes"][0]["entityType"]
    assert_equal "greet", json["changes"][0]["entityName"]
  end
end
