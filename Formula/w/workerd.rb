class Workerd < Formula
  desc "JavaScript and WebAssembly runtime for Cloudflare Workers"
  homepage "https://github.com/cloudflare/workerd"
  url "https://github.com/cloudflare/workerd/archive/refs/tags/v1.20261208.1.tar.gz"
  sha256 "84a3b049e90e990e8bb5c95580a77c016958729ca0782bc0fbdbb354e814f5f4"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/cloudflare/workerd.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4de9712c9bea26ff893f4a9343369fcce7f851ba3309a25351b028929c902df7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "70d40b524cd63ba68a8f1b47c9e3d7e00e94d8f0c6880bbf954dda40f2d6451c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "70d40b524cd63ba68a8f1b47c9e3d7e00e94d8f0c6880bbf954dda40f2d6451c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb0cbdacccbe905ecd686610e03f11d94eea8ba18be098427464bbb2c130a533"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c4173244350fdd9d59ac7449e369d8c7a97b163130e327ca79d578383f4d9b9f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8a49b5eb41ed3dc63cc3a94f4037cb8b37b5258d33c9c80ea4e26307ea62625e"
  end

  depends_on "bazel" => :build
  depends_on "python@3.14" => :build
  depends_on "tcl-tk" => :build

  on_linux do
    depends_on "lld" => :build
    depends_on "llvm" => :build
  end

  # Bazel downloads build dependencies, and the test serves HTTP locally.
  allow_network_access! [:build, :test]

  def install
    # Use Homebrew's Bazel instead of the repository-pinned version.
    rm ".bazelversion"

    ENV.remove "PATH", Superenv.shims_path

    if OS.linux?
      ENV.prepend_path "PATH", formula_opt_bin("llvm")

      # Build with Homebrew's LLVM, lld and the host's C library instead of a downloaded LLVM
      # release and Chromium's Debian sysroot.
      inreplace "build/deps/llvm.MODULE.bazel" do |s|
        s.gsub!(/llvm_version = "[^"]+",/, <<~STARLARK.chomp)
          llvm_version = "#{Formula["llvm"].version}",
              linker = {"": "#{formula_opt_bin("lld")}/ld.lld"},
        STARLARK
        s.gsub!(/^llvm\.sysroot\(\n.*?^\)\n/m, "")
        s.gsub! ', "llvm_linux_x86_64_llvm"', ""
      end
      (buildpath/"build/deps/llvm.MODULE.bazel").append_lines <<~STARLARK
        llvm.toolchain_root(name = "llvm_linux_x86_64", path = "#{formula_opt_prefix("llvm")}")
        llvm.toolchain_root(name = "llvm_linux_aarch64", path = "#{formula_opt_prefix("llvm")}")
      STARLARK
    end

    # Homebrew's Bazel reports a different version string from upstream's, which changes module
    # extension digests in `MODULE.bazel.lock`, so let Bazel refresh it instead of failing.
    args = %W[
      --config=release
      --jobs=#{ENV.make_jobs}
      --lockfile_mode=update
      --repo_contents_cache=
      --action_env=PATH=#{ENV["PATH"]}
      --host_action_env=PATH=#{ENV["PATH"]}
    ]
    # Avoid malformed Rust proc-macro libraries from debug stripping on macOS 27.
    args << "--@rules_rust//:extra_exec_rustc_flag=-Cstrip=none" if OS.mac?

    # workerd's supported build compiles V8 and SQLite itself with patches that aren't upstream
    # (`patches/v8`, `patches/sqlite`), so it can't use the `v8` or `sqlite` formulae.
    system "bazel", "--output_user_root=#{buildpath}/bazel-output", "build", *args,
                    "//src/workerd/server:workerd"
    bin.install "bazel-bin/src/workerd/server/workerd"
  end

  test do
    (testpath/"worker.js").write <<~JS
      export default {
        async fetch() {
          return new Response("Hello from workerd!");
        }
      };
    JS
    port = free_port
    (testpath/"config.capnp").write <<~CAPNP
      using Workerd = import "/workerd/workerd.capnp";
      const config :Workerd.Config = (
        services = [(name = "main", worker = (
          modules = [(name = "worker.js", esModule = embed "worker.js")],
          compatibilityDate = "2026-10-06",
        ))],
        sockets = [(name = "http", address = "127.0.0.1:#{port}", http = (), service = "main")],
      );
    CAPNP

    pid = spawn bin/"workerd", "serve", "config.capnp"
    begin
      assert_equal "Hello from workerd!", shell_output("curl --silent --retry 5 --retry-connrefused " \
                                                       "--retry-delay 1 http://127.0.0.1:#{port}")
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
