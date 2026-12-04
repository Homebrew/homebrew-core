class Bear < Formula
  desc "Generate compilation database for clang tooling"
  homepage "https://github.com/rizsotto/Bear"
  url "https://github.com/rizsotto/Bear/archive/refs/tags/4.3.0.tar.gz"
  sha256 "9205e8418445e5f00bf78f34886ac19e7317200fb1a4a18275a772e0a4a8331d"
  license "GPL-3.0-or-later"
  head "https://github.com/rizsotto/Bear.git", branch: "master"

  bottle do
    manifest_sha256 "bae9af256bf7000c22c634c4a88162e386501e0e9b994a60bb6f158d58bf201f"
    sha256 cellar: :any, arm64_golden_gate: "02cba9fef88b6708caa03dbaf01704e4cf7640ea1d4e80dc634c4d57a19a7d82"
    sha256 cellar: :any, arm64_tahoe:       "d2daf1c46e537f6c4a742111613399959e29c55f5922aa3d3ffde5e0d1fb9259"
    sha256 cellar: :any, arm64_sequoia:     "00760fbaaea18af06f1cdbad8982067ac7d167767851d9023a4c9f0ff6b79753"
    sha256 cellar: :any, arm64_linux:       "ecab8c0dcbfc24eb85c9023d07585e963c9df08c4779b569f0a6c327cea85e5d"
    sha256 cellar: :any, x86_64_linux:      "6ceeb59b9d03871b456e710e03f126eab49f75bd6c304d241dfa2deaf2fd605c"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "lld" => :build
    depends_on "llvm" => :test
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    %w[driver wrapper].each do |crate|
      # Install binaries to `target/release` because `scripts/install.sh` expects them here
      system "cargo", "install", *std_cargo_args(root: "target/release", path: "crates/bear-#{crate}")
    end
    ENV.append_to_rustflags "-C link-arg=-fuse-ld=lld" if OS.linux?
    system "cargo", "build", "--jobs", ENV.make_jobs, "--lib", "--release"

    with_env(PREFIX: prefix) do
      system "scripts/install.sh"
    end
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      int main() {
        printf("hello, world!\\n");
        return 0;
      }
    C
    system bin/"bear", "--", "clang", "test.c"
    assert_path_exists testpath/"compile_commands.json"
  end
end
