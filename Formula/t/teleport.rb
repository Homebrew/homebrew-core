class Teleport < Formula
  desc "Modern SSH server for teams managing distributed infrastructure"
  homepage "https://goteleport.com/"
  # Check https://goteleport.com/download/ for valid versions as some git tags
  # aren't marked as GitHub releases but they correspond to official release
  url "https://github.com/gravitational/teleport/archive/refs/tags/v19.0.2.tar.gz"
  sha256 "4ebbc70768a06b64284d76cfea21f9f05c5733830db92fe8d8d766ce9fe187a5"
  license all_of: ["AGPL-3.0-or-later", "Apache-2.0"]
  head "https://github.com/gravitational/teleport.git", branch: "master"

  # Teleport first does a commercial release and then has a delayed open-source
  # git tag. Not all tags are marked as GitHub releases so we check that the
  # tag has a corresponding official release version.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :git do |tags, regex|
      data = JSON.parse(Homebrew::Livecheck::Strategy.page_content("https://rlz.teleport.sh/versions")[:content])
      released_versions = data.fetch("supportedMajors", []).flat_map { |major| data.dig("versions", major) }
      tagged_versions = tags.filter_map { |tag| tag[regex, 1] }
      tagged_versions & released_versions
    end
  end

  bottle do
    manifest_sha256 "ca01a3f649fa2ccb2dd42fb6e8c313dfaec9759eebf5d78543aecd75889aa7dd"
    sha256 cellar: :any, arm64_golden_gate: "9cb4711e5240aa51cfc3ffa4519a0d274189085ea57f43174171b2ec02007f27"
    sha256 cellar: :any, arm64_tahoe:       "4bd92304878fcdd59275b244e0544e113a3f16a44760797bba102fe32f6cbe3a"
    sha256 cellar: :any, arm64_sequoia:     "b6d0795370e95947875a2f542358a971186aaf7ab745e3130b8091bdb8aebd40"
    sha256 cellar: :any, arm64_linux:       "67b8c6909491245edafaa58f104350047dc8121ac96ee6e2cf216d3608115327"
    sha256 cellar: :any, x86_64_linux:      "95426cd2d0e556af209348735b57f46b25c0ee187eb8fc48dd2ce6c7d12e8b0c"
  end

  depends_on "binaryen" => :build
  depends_on "go" => :build
  depends_on "lld" => :build
  depends_on "llvm" => :build
  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "pnpm" => :build
  depends_on "rust" => :build
  depends_on "rust-wasm" => :build
  depends_on "libfido2"

  conflicts_with "etsh", because: "both install `tsh` binaries"

  resource "wasm-bindgen" do
    url "https://static.crates.io/crates/wasm-bindgen-cli/wasm-bindgen-cli-0.2.130.crate"
    sha256 "c37f6904387d19a319525c74af274c73912f3871c35555aa49f3ea64ebb2fc7a"

    livecheck do
      url "https://raw.githubusercontent.com/gravitational/teleport/refs/tags/v#{LATEST_VERSION}/Cargo.lock"
      regex(/name\s*=\s*"wasm-bindgen".*?version\s*=\s*["'](\d+(?:\.\d+)+)["']/im)
    end
  end

  allow_network_access! :test

  def fetch
    # Prevent pnpm from downloading another copy due to `packageManager` feature
    (buildpath/"pnpm-workspace.yaml").append_lines <<~YAML
      pmOnFail: ignore
    YAML

    system "pnpm", "with", "current", "install", "--frozen-lockfile", "--ignore-scripts"
    system "go", "mod", "download"
    system "go", "mod", "download", "-C", "build.assets/tooling"
    system "cargo", "fetch", "--locked" # need all targets
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "tool/fdpass-teleport/Cargo.toml"

    resource("wasm-bindgen").stage do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    # Workaround to avoid patchelf corruption when cgo is required
    if OS.linux? && Hardware::CPU.arm64?
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    resource("wasm-bindgen").stage do
      system "cargo", "install", *std_cargo_args(root: buildpath)
    end
    ENV.prepend_path "PATH", buildpath/"bin"

    # Reduce overlinking with OpenSSL
    ENV.append "CGO_LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac?

    # Avoid passing incorrect target-cpu to wasm
    ENV.delete "HOMEBREW_RUSTFLAGS"

    # Build C code in wasm crates with LLVM as the host `CC` (GCC on Linux) cannot target wasm
    ENV["CC_wasm32_unknown_unknown"] = formula_opt_bin("llvm")/"clang"
    ENV["AR_wasm32_unknown_unknown"] = formula_opt_bin("llvm")/"llvm-ar"
    ENV["OBJCOPY"] = formula_opt_bin("llvm")/"llvm-objcopy"

    # Workaround for error: The CPU Jitter random number generator must not be compiled with optimizations.
    # Issue ref: https://github.com/aws/aws-lc-rs/issues/1097
    ENV["AWS_LC_SYS_NO_JITTER_ENTROPY"] = "1"

    # Linux-only `teleport-update` needs Teleport's signing keys; without them it refuses all updates
    ENV["TELEPORT_UPDATE_DEV_BUILD"] = "1" if OS.linux?

    # Go 1.27.4+ rejects `-l:librdp_client.a` and Rust's LLVM bitcode `.rcgu.o` files in the `-L` Cargo target dir
    # https://github.com/golang/go/issues/83307, https://github.com/gravitational/teleport/issues/69974
    ENV["CGO_LDFLAGS_ALLOW"] = "(-l:librdp_client\\.a|.*\\.rcgu\\.o)"

    inreplace "Makefile" do |s|
      # Workaround for Homebrew's installation layout as rust cannot find rust-wasm
      s.gsub! %q(RUSTFLAGS='--cfg getrandom_backend="wasm_js"'),
              %Q(RUSTFLAGS='--cfg getrandom_backend="wasm_js" --sysroot #{HOMEBREW_PREFIX} --codegen linker=wasm-ld')

      # avoid building another wasm-opt
      s.gsub!(/^(ensure-wasm-deps: .*) ensure-wasm-opt( .*)?$/, "\\1\\2")
    end

    # TODO: Makefile expects git clone but not possible while private enterprise submodule is referenced:
    # https://github.com/gravitational/teleport/commit/dbf752d73b99639cd9b64cfd9fef047806f61863
    inreplace "integrations/terraform-modules/gen/docs.sh",
              "$(git rev-parse --show-prefix)",
              "integrations/terraform-modules/gen/"

    ENV.deparallelize { system "make", "full", "FIDO2=dynamic", "LLVM_DIR=#{formula_opt_prefix("llvm")}" }
    # Linux `sessionhelper` is embedded in `teleport`, so skip its standalone build artifacts
    bin.install Dir["build/*"] - Dir["build/sessionhelper*"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/teleport version")
    assert_match version.to_s, shell_output("#{bin}/tsh version")
    assert_match version.to_s, shell_output("#{bin}/tctl version")

    mkdir testpath/"data"
    (testpath/"config.yml").write <<~YAML
      version: v2
      teleport:
        nodename: testhost
        data_dir: #{testpath}/data
        log:
          output: stderr
          severity: WARN
    YAML

    spawn bin/"teleport", "start", "--roles=proxy,node,auth", "--config=#{testpath}/config.yml"
    sleep 10
    system "curl", "--insecure", "https://localhost:3080"

    status = shell_output("#{bin}/tctl status --config=#{testpath}/config.yml")
    assert_match(/Cluster:\s*testhost/, status)
    assert_match(/Version:\s*#{version}/, status)
  end
end
