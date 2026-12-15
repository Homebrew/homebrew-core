class Workerd < Formula
  desc "JavaScript and WebAssembly runtime for Cloudflare Workers"
  homepage "https://github.com/cloudflare/workerd"
  url "https://github.com/cloudflare/workerd/archive/refs/tags/v1.20261213.1.tar.gz"
  sha256 "ff740fcbc9685aa4104ee1d3361fe35192a050e5845c8c7195afc026fd2dbf3f"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/cloudflare/workerd.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e31a0665817693cefb3fe144284e168888bbbcdccf3754fead44e3dbe7e54a28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21347c44ec36504cef220c5564f1825efc923848e10e8e5922e64249e02c20a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21347c44ec36504cef220c5564f1825efc923848e10e8e5922e64249e02c20a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1991e7182340a14c56de79e3bde3a6798f0a0a60ab37c792bf21f333c19f0e0f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8dbfdb13b4bff651a5651f466e0236e45925a6227a1dae9aa785a9d384b1c753"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bbd2b6cbf34b948ada86badef641ee3520a48149a745f8bb5bc389afc439af91"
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
