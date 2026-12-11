class Workerd < Formula
  desc "JavaScript and WebAssembly runtime for Cloudflare Workers"
  homepage "https://github.com/cloudflare/workerd"
  url "https://github.com/cloudflare/workerd/archive/refs/tags/v1.20261006.1.tar.gz"
  sha256 "5dc1faa5fc15f4489b8f3cabe58391b494a42b18c756b318c34ee0cc5b8b6b8a"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/cloudflare/workerd.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "25180bec7c96ccb5fd35aa958a46a32cd04fdeba533f36f12238aaee56e0b8db"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0f9c608966dc3bdf9f03760dc188adceecee126640bed66ad878c427464d9016"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e07994c1fb9259e135300e1093d5a3640d624e9c11b5d2e64cb629f67e2dac9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "146a06df59b43a0f0918bb4b8936f4056fab211dfc145fd50d3a9375d603d97b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5065ec51e9f2ad72ad0c391d7c47c743a8331268effe670fc48178554471a097"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5de9da5c61138567e177213ea0668829d59176399783c87db886a74d9f2e48d8"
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
    ENV.prepend_path "PATH", formula_opt_bin("llvm") if OS.linux?

    args = %W[
      --config=release
      --jobs=#{ENV.make_jobs}
      --repo_contents_cache=
      --action_env=PATH=#{ENV["PATH"]}
      --host_action_env=PATH=#{ENV["PATH"]}
    ]
    if OS.linux?
      args += %W[
        --linkopt=-L#{formula_opt_lib("llvm")}
        --host_linkopt=-L#{formula_opt_lib("llvm")}
        --host_linkopt=-Wl,-rpath,#{formula_opt_lib("llvm")}
      ]
    end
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
