class Bear < Formula
  desc "Generate compilation database for clang tooling"
  homepage "https://github.com/rizsotto/Bear"
  url "https://github.com/rizsotto/Bear/archive/refs/tags/4.3.1.tar.gz"
  sha256 "1d52c381e4b21f78f59c79d9732cae7df65d60c516e418cd193fb6516404a103"
  license "GPL-3.0-or-later"
  head "https://github.com/rizsotto/Bear.git", branch: "master"

  bottle do
    manifest_sha256 "c06c56bf16839abd1231365327bee7a099439f1367fb4a6ed860658a8629d0c7"
    sha256 cellar: :any, arm64_golden_gate: "8eb79b813d5556702aeb7b2605b14c94142792b77c7eae255b1742c4c2370c06"
    sha256 cellar: :any, arm64_tahoe:       "bd737ce14e70d653be30e30954c8cb391d2283a310236b6ac1fbd134422dfe6b"
    sha256 cellar: :any, arm64_sequoia:     "c197d1eb445cd75337e9a2f1e66e809ccb470b7ad9b1f491fd66978e2a51596a"
    sha256 cellar: :any, arm64_linux:       "e23371dc2910861b890c14aad3b636388a71e5070bcc4e85f7af9128e55f0934"
    sha256 cellar: :any, x86_64_linux:      "e8d4fadcbb341ef95ebf815290bd58007b70835c359869b7e29e11a56887ab2b"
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
