class Rust < Formula
  desc "Safe, concurrent, practical language"
  homepage "https://www.rust-lang.org/"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1
  compatibility_version 1
  head "https://github.com/rust-lang/rust.git", branch: "main"

  stable do
    url "https://static.rust-lang.org/dist/rustc-1.101.0-src.tar.gz"
    sha256 "83da4a5bfe2f4e7982e03cf7ba803006a6e7d288a1c7b6d8a98ebcb2eb5a0edf"

    # From https://github.com/rust-lang/rust/blob/#{version}/src/stage0
    # HEAD does not use these as it needs a nightly rust
    resource "rustc-bootstrap" do
      livecheck do
        url "https://raw.githubusercontent.com/rust-lang/rust/refs/tags/#{LATEST_VERSION}/src/stage0"
        regex(/^compiler_version=v?(\d+(?:\.\d+)+)$/i)
      end

      on_macos do
        on_arm do
          url "https://static.rust-lang.org/dist/2026-11-12/rustc-1.100.0-aarch64-apple-darwin.tar.xz", using: :nounzip
          sha256 "3fcd7f1709f62dda58bf4db2dcfd630a451e750aadaaa551a21cc4a627a37b4c"
        end
        on_intel do
          url "https://static.rust-lang.org/dist/2026-11-12/rustc-1.100.0-x86_64-apple-darwin.tar.xz", using: :nounzip
          sha256 "d788934c1fdca7f59217bc4de90641b80cc20e4764b449aaa2dda96392378c63"
        end
      end
      on_linux do
        on_arm do
          url "https://static.rust-lang.org/dist/2026-11-12/rustc-1.100.0-aarch64-unknown-linux-gnu.tar.xz", using: :nounzip
          sha256 "fcbfa5b8a0cb28f0c4edfb6dda6910ee910993db31f05258613f5cd5b851263a"
        end
        on_intel do
          url "https://static.rust-lang.org/dist/2026-11-12/rustc-1.100.0-x86_64-unknown-linux-gnu.tar.xz", using: :nounzip
          sha256 "f1d0b1dec81dab6f523cd098507763487b0d4bd7fd2c87582f154128719be03b"
        end
      end
    end

    # From https://github.com/rust-lang/rust/blob/#{version}/src/stage0
    resource "cargo-bootstrap" do
      livecheck do
        url "https://raw.githubusercontent.com/rust-lang/rust/refs/tags/#{LATEST_VERSION}/src/stage0"
        regex(/^compiler_version=v?(\d+(?:\.\d+)+)$/i)
      end

      on_macos do
        on_arm do
          url "https://static.rust-lang.org/dist/2026-11-12/cargo-1.100.0-aarch64-apple-darwin.tar.xz", using: :nounzip
          sha256 "7e18265d2d2cda8dec6cac4d0faa3bbafe927b401e5185350abc7d669f9adafb"
        end
        on_intel do
          url "https://static.rust-lang.org/dist/2026-11-12/cargo-1.100.0-x86_64-apple-darwin.tar.xz", using: :nounzip
          sha256 "b597b59d15b19469b8ee19d2800217d8946511e4a8d930ff839bf7688b15a7c6"
        end
      end
      on_linux do
        on_arm do
          url "https://static.rust-lang.org/dist/2026-11-12/cargo-1.100.0-aarch64-unknown-linux-gnu.tar.xz", using: :nounzip
          sha256 "d07ee80eb6ba3c5845c554ac88086e1ff5d63f83d99c3c09cb32504cbedd6844"
        end
        on_intel do
          url "https://static.rust-lang.org/dist/2026-11-12/cargo-1.100.0-x86_64-unknown-linux-gnu.tar.xz", using: :nounzip
          sha256 "7e29ce07d7c6e92d1826870575ba27d57fff6cb3e754aa57d99099cb88fab35d"
        end
      end
    end

    # From https://github.com/rust-lang/rust/blob/#{version}/src/stage0
    resource "rust-std-bootstrap" do
      livecheck do
        url "https://raw.githubusercontent.com/rust-lang/rust/refs/tags/#{LATEST_VERSION}/src/stage0"
        regex(/^compiler_version=v?(\d+(?:\.\d+)+)$/i)
      end

      on_macos do
        on_arm do
          url "https://static.rust-lang.org/dist/2026-11-12/rust-std-1.100.0-aarch64-apple-darwin.tar.xz", using: :nounzip
          sha256 "9345645b6f56eea28bf8cc2c0f628a61d507a688f91c1bec5ae6bfad216a16c7"
        end
        on_intel do
          url "https://static.rust-lang.org/dist/2026-11-12/rust-std-1.100.0-x86_64-apple-darwin.tar.xz", using: :nounzip
          sha256 "1cc179e8e58af18b6fcfc095065a75fb6ed9afb9e33dc7fd596551cf755efe9f"
        end
      end
      on_linux do
        on_arm do
          url "https://static.rust-lang.org/dist/2026-11-12/rust-std-1.100.0-aarch64-unknown-linux-gnu.tar.xz", using: :nounzip
          sha256 "c73f62fbe5d837f9807ed9e0076575dd8d3475c79af2b30e3570d328e6713f8f"
        end
        on_intel do
          url "https://static.rust-lang.org/dist/2026-11-12/rust-std-1.100.0-x86_64-unknown-linux-gnu.tar.xz", using: :nounzip
          sha256 "4591b6486594ded52ecd6135db95bf9355bbd3ca7a380888b141528bbcf9a5d4"
        end
      end
    end
  end

  bottle do
    manifest_sha256 "81de348a8cbe21a73044eabad52efa7eede007949d6bfa67d7c8583cd1f21a05"
    sha256 cellar: :any, arm64_golden_gate: "5997f8919df23dfc35031e4fdef9a370aa4c4e840ef27626da446f3c93e72761"
    sha256 cellar: :any, arm64_tahoe:       "8e98b48a26224c0e455ce3e224e5ddb8b05623833d59da13d1a91dcff153f55a"
    sha256 cellar: :any, arm64_sequoia:     "856765eee357f7f2ba8f7926702a6bb3f3f008ea6fd7500684a2e53711abe628"
    sha256 cellar: :any, arm64_linux:       "58b1954f469268fe8f0ae816fd6cfbec6368877cbc80bff7e5bc459ed803404f"
    sha256 cellar: :any, x86_64_linux:      "c5893721adef6a4bc77d78915dc5805990030f0ea48162cd3c0bec677690eb60"
  end

  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/rust-lang/rust/issues/167894
  depends_on "libssh2"
  depends_on "llvm"
  depends_on "openssl@4"
  depends_on "pkgconf"
  depends_on "sqlite"

  uses_from_macos "python" => :build
  uses_from_macos "curl"

  # Required by Rust, see https://github.com/rust-lang/rust/issues/39870
  preserve_rpath

  link_overwrite "etc/bash_completion.d/cargo"
  # These used to belong in `rustfmt`.
  link_overwrite "bin/cargo-fmt", "bin/git-rustfmt", "bin/rustfmt", "bin/rustfmt-*"

  deny_network_access!

  def fetch
    return unless build.head?

    system "./x.py", "vendor"

    # These follow the instructions output by `x.py vendor` to use the vendored packages
    # https://github.com/rust-lang/rust/blob/1.100.1/src/bootstrap/src/core/build_steps/vendor.rs#L83-L87
    (buildpath/".cargo").mkpath
    (buildpath/".cargo/config.toml").write <<~TOML
      [source.crates-io]
      replace-with = "vendored-sources"

      [source."git+https://github.com/rust-lang/team"]
      git = "https://github.com/rust-lang/team"
      replace-with = "vendored-sources"

      [source.vendored-sources]
      directory = "vendor"
    TOML

    (buildpath/"library/.cargo").mkpath
    (buildpath/"library/.cargo/config.toml").write <<~TOML
      [source.crates-io]
      replace-with = "vendored-sources"

      [source.vendored-sources]
      directory = "vendor"
    TOML
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    # https://docs.rs/openssl/latest/openssl/#manual
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"

    if OS.mac?
      # Requires the CLT to be the active developer directory if Xcode is installed
      ENV["SDKROOT"] = MacOS.sdk_path
      # Fix build failure for compiler_builtins "error: invalid deployment target
      # for -stdlib=libc++ (requires OS X 10.7 or later)"
      ENV["MACOSX_DEPLOYMENT_TARGET"] = MacOS.version

      # Match the value used by Rust CI at
      # https://github.com/rust-lang/rust/blob/main/src/ci/github-actions/jobs.yml
      ENV["MACOSX_STD_DEPLOYMENT_TARGET"] = Hardware::CPU.arm? ? "11.0" : "10.12"

      inreplace "src/tools/cargo/Cargo.toml",
                /^curl\s*=\s*"(.+)"$/,
                'curl = { version = "\\1", features = ["force-system-lib-on-osx"] }'
    end

    if build.stable?
      # Verify resource versions otherwise the build script will download them
      # TODO: `deny_network_access!` can help but will break HEAD build
      bootstrap_version = File.read("src/stage0")[/^compiler_version=v?(\d+(?:\.\d+)+)$/, 1]
      if (resource_version = resource("rustc-bootstrap").version) != bootstrap_version
        odie "Expected #{bootstrap_version} for bootstrap but got #{resource_version}!"
      end

      cache_date = File.basename(File.dirname(resource("rustc-bootstrap").url))
      build_cache_directory = buildpath/"build/cache"/cache_date

      resource("rustc-bootstrap").stage build_cache_directory
      resource("cargo-bootstrap").stage build_cache_directory
      resource("rust-std-bootstrap").stage build_cache_directory
    end

    # rust-analyzer is available in its own formula.
    tools = %w[
      analysis
      cargo
      clippy
      rustdoc
      rustfmt
      rust-analyzer-proc-macro-srv
      rust-demangler
      src
    ]
    release_channel = build.head? ? "nightly" : "stable"
    llvm_prefix = dep("llvm").opt_prefix
    args = %W[
      --prefix=#{prefix}
      --sysconfdir=#{etc}
      --tools=#{tools.join(",")}
      --llvm-root=#{llvm_prefix}
      --enable-llvm-link-shared
      --enable-profiler
      --enable-vendor
      --disable-cargo-native-static
      --disable-docs
      --disable-lld
      --release-channel=#{release_channel}
      --release-description=#{tap.user}
      --set=build.allocator=jemalloc
    ]
    # Restrict slower optimizations to bottling
    # https://github.com/rust-lang/rust/blob/main/src/doc/rustc-dev-guide/src/building/optimized-build.md
    if build.bottle?
      args += %w[
        --set=rust.lto=thin
        --set=rust.codegen-units=1
      ]
    end

    system "./configure", *args
    system "make"
    system "make", "install"

    bash_completion.install etc/"bash_completion.d/cargo"
    (lib/"rustlib/src/rust").install "library"
    rm([
      bin.glob("*.old"),
      lib/"rustlib/install.log",
      lib/"rustlib/uninstall.sh",
      (lib/"rustlib").glob("manifest-*"),
    ])
    return unless OS.mac?

    # Replace the renamed llvm-objcopy with a symlink to make sure it can find libLLVM
    arch = Hardware::CPU.arm? ? :aarch64 : Hardware::CPU.arch
    rust_objcopy = lib/"rustlib/#{arch}-apple-darwin/bin/rust-objcopy"
    llvm_objcopy = dep("llvm").opt_bin/"llvm-objcopy"
    rm(rust_objcopy)
    ln_sf llvm_objcopy.relative_path_from(rust_objcopy.dirname), rust_objcopy
  end

  def caveats
    <<~EOS
      Link this toolchain with `rustup` under the name `system` with:
        rustup toolchain link system "$(brew --prefix rust)"

      If you use rustup, avoid PATH conflicts by following instructions in:
        brew info rustup
    EOS
  end

  test do
    require "utils/linkage"

    system bin/"rustdoc", "-h"
    (testpath/"hello.rs").write <<~RUST
      fn main() {
        println!("Hello World!");
      }
    RUST
    system bin/"rustc", "hello.rs"
    assert_equal "Hello World!\n", shell_output("./hello")
    system bin/"cargo", "new", "hello_world", "--bin"
    assert_equal "Hello, world!", cd("hello_world") { shell_output("#{bin}/cargo run").split("\n").last }

    assert_match <<~EOS, shell_output("#{bin}/rustfmt --check hello.rs", 1)
       fn main() {
      -  println!("Hello World!");
      +    println!("Hello World!");
       }
    EOS

    # We only check the tools' linkage here. No need to check rustc.
    expected_linkage = {
      bin/"cargo" => [
        formula_opt_lib("libssh2")/shared_library("libssh2"),
        dep("libgit2").opt_lib/shared_library("libgit2"),
        dep("openssl").opt_lib/shared_library("libssl"),
      ],
    }
    expected_linkage[bin/"cargo"] << if OS.mac?
      dep("openssl").opt_lib/shared_library("libcrypto")
    else
      formula_opt_lib("curl")/shared_library("libcurl")
    end
    missing_linkage = []
    expected_linkage.each do |binary, dylibs|
      dylibs.each do |dylib|
        next if Utils.binary_linked_to_library?(binary, dylib)

        missing_linkage << "#{binary} => #{dylib}"
      end
    end
    assert missing_linkage.empty?, "Missing linkage: #{missing_linkage.join(", ")}"
  end
end
