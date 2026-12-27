class CloudflareQuiche < Formula
  desc "Savoury implementation of the QUIC transport protocol and HTTP/3"
  homepage "https://docs.quic.tech/quiche/"
  url "https://github.com/cloudflare/quiche.git",
      tag:      "0.30.2",
      revision: "39247d722b59b470723cc4dad51ed2bad9f63d46"
  license "BSD-2-Clause"
  head "https://github.com/cloudflare/quiche.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cb8a382d7eefa6f3c92fa9b1167be389ffbdc388cd48b7610a1c9662896341e0"
    sha256 cellar: :any, arm64_golden_gate: "6804d8150f78d5c910eed2c1b5412d739866c99c78615c66b14957c01ff6bcab"
    sha256 cellar: :any, arm64_tahoe:       "2b608748c2ec8f2ee133b425882a880f86fca5bfacb728600faeb7b2d5810198"
    sha256 cellar: :any, arm64_sequoia:     "ccfae4d7f48d4f9acf562d6120ce125b76857ab473bd4cf60218048e9aaf33fa"
    sha256 cellar: :any, arm64_linux:       "e290da58b9e2abb13cc08b899d8f236a327431e47e6f7b75f657ac4dbaa49365"
    sha256 cellar: :any, x86_64_linux:      "11b96591504d07d1153edadec931e8b6e8beee088bf67a1ef089f379e7454885"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "fontconfig"

  uses_from_macos "llvm" => :build

  allow_network_access! :test

  def fetch
    # `Cargo.lock` files are ignored
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps")

    system "cargo", "build", "--jobs", ENV.make_jobs, "--lib", "--features", "ffi,pkg-config-meta", "--release"
    lib.install "target/release/libquiche.a"
    include.install "quiche/include/quiche.h"

    # install dylib with version and symlink
    full_versioned_dylib = shared_library("libquiche", version.major_minor_patch.to_s)
    lib.install "target/release/#{shared_library("libquiche")}" => full_versioned_dylib
    lib.install_symlink full_versioned_dylib => shared_library("libquiche")
    lib.install_symlink full_versioned_dylib => shared_library("libquiche", version.major.to_s)
    lib.install_symlink full_versioned_dylib => shared_library("libquiche", version.major_minor.to_s)

    # install pkgconfig file
    pc_path = "target/release/quiche.pc"
    # the pc file points to the tmp dir, so we need inreplace
    inreplace pc_path do |s|
      s.gsub!(/includedir=.+/, "includedir=#{include}")
      s.gsub!(/libdir=.+/, "libdir=#{lib}")
    end
    (lib/"pkgconfig").install pc_path
  end

  test do
    assert_match "your browser used <strong>HTTP/3</strong>",
                 shell_output("#{bin}/quiche-client https://cloudflare-quic.com/")
    (testpath/"test.c").write <<~C
      #include <quiche.h>
      int main() {
        quiche_config *config = quiche_config_new(0xbabababa);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lquiche", "-o", "test"
    system "./test"
  end
end
