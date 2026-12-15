class Pixtuoid < Formula
  desc "Terminal pixel-art office for AI coding agents"
  homepage "https://github.com/IvanWng97/pixtuoid"
  url "https://github.com/IvanWng97/pixtuoid/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "8b761c22c4639e53e0df3c439bc8c0d8e42e0bd1b78154df3eede7348bb67d6b"
  license "MIT"
  head "https://github.com/IvanWng97/pixtuoid.git", branch: "main"

  bottle do
    manifest_sha256 "d81053847f36597454262dafa2ff39e61916d692abbfe1c57b8b735310dabfcc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "422c11b58bc1aea59379925ea57685a4edaa232ed98d18fc468a75525b1027f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1e1a6248fbdb425f4881d91531c3c506a2e432bef323e00f22d3e93bd6393921"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5c9de81506fceec0200d9f32dd162c222da14f558312ad5e8f008ce75b0ce3e7"
    sha256 cellar: :any,                 arm64_linux:       "76609e1aa64cccbaff1c78154ffa2b0768fed92c0ad48b0c410a48538c8525e8"
    sha256 cellar: :any,                 x86_64_linux:      "2bffe0c12835f599f330ec8160b71cc9c310b5d318b3ff7beec1252919aa3610"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", "--locked", "--target", "host-tuple"
  end

  def install
    # Drop upstream's x86_64 Linux lld linker pin
    rm ".cargo/config.toml"

    system "cargo", "install", *std_cargo_args(path: "crates/pixtuoid")
    system "cargo", "install", *std_cargo_args(path: "crates/pixtuoid-hook")

    (man1/"pixtuoid.1").write Utils.safe_popen_read(bin/"pixtuoid", "man")
    generate_completions_from_executable(bin/"pixtuoid", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pixtuoid --version")

    # The test sandbox denies binding the default endpoint under /tmp
    ENV["XDG_RUNTIME_DIR"] = testpath
    assert_match "delivered a test event", shell_output("#{bin}/pixtuoid doctor")
  end
end
