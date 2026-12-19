class Opencode < Formula
  desc "AI coding agent, built for the terminal"
  homepage "https://opencode.ai"
  url "https://github.com/anomalyco/opencode/archive/refs/tags/v2.6.7.tar.gz"
  sha256 "0f77d5d2b259c8149bc89bbb5ef4d18cc659f336c64bca553aa8f103f2ef1f1c"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "4e06345f1269c511cee14070aa525e4d1f652275b477ace681f6176c8d6916ea"
    sha256 arm64_golden_gate: "fcbc394db92b08f272147006029761dd145b10eca53587034c8302722ec3cd44"
    sha256 arm64_tahoe:       "c5f2388fe1768a5ac421c6fd2d08d211485b22d5b599a105bb0d7a59a953881f"
    sha256 arm64_sequoia:     "d7c4262184bf1cd61ed0565edf2650edf26cc6719cf811e6b63659860b2f9827"
    sha256 arm64_linux:       "88d54acb5f8e911cce9fecb89b344b39d1d36b167ddae2b6ed4e35185762463b"
    sha256 x86_64_linux:      "6e0b21e4540b150616d40eff53b60efaac2d14c4caaab7cd5792e85533d098d8"
  end

  depends_on "binaryen" => :build
  depends_on "bun" => :build
  depends_on "lld" => :build
  depends_on "powershell" => :build
  depends_on "rust" => :build
  depends_on "rust-wasm" => :build
  depends_on "zig" => :build
  depends_on "zig@0.16" => :build
  depends_on "ripgrep"

  on_linux do
    depends_on "icu4c@79"
  end

  # opencode-pty's build.rs requires a git checkout of the revision in its `ghostty-revision` file
  resource "ghostty" do
    url "https://github.com/ghostty-org/ghostty.git",
        revision: "ab0b9da9e88fcb4b0533a1854e84628f663930af"
    version "ab0b9da9e88fcb4b0533a1854e84628f663930af"

    livecheck do
      url "https://raw.githubusercontent.com/anomalyco/opencode/refs/tags/v#{LATEST_VERSION}/packages/process-daemon/ghostty-revision"
      regex(/^(\h{40})$/i)
    end
  end

  resource "ghostty-vt" do
    url "https://tip.files.ghostty.org/83fb95624b0439ee660c2679b43b38c8b63769cd/libghostty-vt-source.tar.gz"
    version "83fb95624b0439ee660c2679b43b38c8b63769cd"
    sha256 "ed57ae9b95581c88f2614e976c1d3f146c02d443a3c26139200eb9de6e645eb4"

    livecheck do
      url "https://raw.githubusercontent.com/anomalyco/opencode/refs/tags/v#{LATEST_VERSION}/packages/desktop/crates/terminal/build_support.rs"
      regex(/GHOSTTY_COMMIT.*?=\s*"(\h{40})"/i)
    end
  end

  # Ghostty's `translate_c` dependency pins `arocc` on codeberg.org, which fails under Zig's fetcher.
  # Mirror upstream's `prefetch_arocc` workaround using the GitHub archive.
  resource "arocc" do
    url "https://github.com/Vexu/arocc/archive/d0c8c4d9c55daa7ef6e40cf0f630a5b5e900989b.tar.gz"
    version "d0c8c4d9c55daa7ef6e40cf0f630a5b5e900989b"
    sha256 "423d54bb68d08b457459e9467832ddf8049611563ebb0fef9867e13d94513d98"

    livecheck do
      url "https://raw.githubusercontent.com/anomalyco/opencode/refs/tags/v#{LATEST_VERSION}/packages/desktop/crates/terminal/build.rs"
      regex(/AROCC_GITHUB.*?#(\h{40})"/i)
    end
  end

  resource "rune" do
    url "https://github.com/anomalyco/rune/archive/591bc516d500b169855c176a50eab40f38c11dec.tar.gz"
    version "591bc516d500b169855c176a50eab40f38c11dec"
    sha256 "88349379e4df24ece71fdf4375fe1ef4baf43a64070d77d4ee5380ff6f3ce2da"

    livecheck do
      url "https://raw.githubusercontent.com/anomalyco/opencode/refs/tags/v#{LATEST_VERSION}/packages/desktop/Cargo.toml"
      regex(/^rune\s*=.*?rev\s*=\s*"(\h{40})"/i)
    end
  end

  resource "wasm-bindgen" do
    url "https://static.crates.io/crates/wasm-bindgen-cli/wasm-bindgen-cli-0.2.129.crate"
    sha256 "5fd044ed178958a277eeaf21f3d384287b0f4428d38c019141df01da9c03168c"

    livecheck do
      url "https://raw.githubusercontent.com/anomalyco/opencode/refs/tags/v#{LATEST_VERSION}/packages/desktop/Cargo.lock"
      regex(/name\s*=\s*"wasm-bindgen".*?version\s*=\s*["'](\d+(?:\.\d+)+)["']/im)
    end
  end

  allow_network_access! :test

  def fetch
    (buildpath/"ghostty").install resource("ghostty")
    cd "ghostty" do
      system formula_opt_bin("zig@0.16")/"zig", "build", "--fetch=all"
    end

    (buildpath/"ghostty-vt").install resource("ghostty-vt")
    cd "ghostty-vt" do
      with_env(ZIG_GLOBAL_CACHE_DIR: buildpath/"ghostty-vt-cache/zig-pkg-cache") do
        # Zig 0.17's `zig fetch <tarball>` mis-packs the temp dir, so pass the extracted root directory.
        resource("arocc").stage do
          system formula_opt_bin("zig")/"zig", "fetch", "."
        end
        system formula_opt_bin("zig")/"zig", "build", "--fetch=all"
      end
    end

    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "packages/process-daemon/Cargo.toml"
    system "cargo", "fetch", "--locked", "--manifest-path", "packages/desktop/Cargo.toml"
    system "cargo", "fetch", "--locked", "--manifest-path", "packages/desktop/tools/terminal-wasm/Cargo.toml"

    resource("wasm-bindgen").stage do
      system "cargo", "fetch", *std_cargo_fetch_args
    end

    resource("rune").stage do
      system "cargo", "fetch", *std_cargo_fetch_args
      system "cargo", "fetch", "--locked", "--manifest-path", "tools/mermaid-wasm/Cargo.toml"
      system "cargo", "fetch", "--locked", "--manifest-path", "tools/spell-wasm/Cargo.toml"
    end

    system "bun", "install", "--frozen-lockfile"
  end

  def install
    ENV["GHOSTTY_SOURCE_DIR"] = buildpath/"ghostty"
    ENV["OPENCODE_PTY_BIN"] = buildpath/"opencode-pty/bin/opencode-pty"
    ENV["OPENCODE_VERSION"] = version.to_s
    ENV["OPENCODE_CHANNEL"] = "latest"
    ENV["OPENCODE_ZIG_CPU"] = Hardware.zig_cpu(ENV.effective_arch).to_s

    # Build the persistent PTY helper from source instead of embedding the prebuilt npm binary
    with_env(PATH: "#{formula_opt_bin("zig@0.16")}:#{ENV["PATH"]}") do
      system "cargo", "install", *std_cargo_args(path: "packages/process-daemon", root: buildpath/"opencode-pty")
    end

    resource("wasm-bindgen").stage do
      system "cargo", "install", *std_cargo_args(root: buildpath/"wasm-bindgen")
    end

    wasm_opt = formula_opt_bin("binaryen")/"wasm-opt"
    wasm_opt_flags = %w[
      -Oz --converge --enable-bulk-memory --enable-nontrapping-float-to-int
      --enable-sign-ext --enable-mutable-globals --enable-reference-types --enable-multivalue
    ]
    wasm_env = {
      "PATH"                                       => "#{buildpath}/wasm-bindgen/bin:#{ENV["PATH"]}",
      "HOMEBREW_RUSTFLAGS"                         => nil,
      "CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_LINKER" => "wasm-ld",
      "CARGO_NET_OFFLINE"                          => "true",
    }
    base_wasm_flags = ["--sysroot", HOMEBREW_PREFIX]

    (buildpath/"rune").install resource("rune")
    with_env(RUNE_CLI_REV: resource("rune").version.to_s) do
      system "cargo", "install", *std_cargo_args(path: "rune/crates/rune-cli", root: buildpath/"rune-cli")
    end

    guest_wasms = {
      "MERMAID_WASM"  => [buildpath/"rune/tools/mermaid-wasm/Cargo.toml", "mermaid_wasm.wasm", 67_108_864],
      "SPELL_WASM"    => [buildpath/"rune/tools/spell-wasm/Cargo.toml", "spell_wasm.wasm", 268_435_456],
      "TERMINAL_WASM" => [
        buildpath/"packages/desktop/tools/terminal-wasm/Cargo.toml",
        "terminal_wasm.wasm",
        268_435_456,
        "--enable-extended-const",
      ],
    }.transform_values do |manifest, bin_name, max_mem, *extra_opt_flags|
      key = bin_name.delete_suffix(".wasm")
      target_dir = buildpath/"#{key}-target"
      out_wasm = buildpath/bin_name.tr("_", "-")
      rustflags = [*base_wasm_flags, "-C", "link-arg=--max-memory=#{max_mem}"].join("\x1f")
      # Let the terminal crate's build.rs build libghostty-vt from the staged source
      # using the seeded Zig cache, instead of replicating its `zig build` flags here.
      ghostty_vt_env = {
        "GHOSTTY_SOURCE_DIR"      => buildpath/"ghostty-vt",
        "GHOSTTY_VT_CACHE_DIR"    => buildpath/"ghostty-vt-cache",
        "ZIG"                     => formula_opt_bin("zig")/"zig",
        "CARGO_ENCODED_RUSTFLAGS" => rustflags,
      }
      with_env(wasm_env.merge(ghostty_vt_env)) do
        system "cargo", "build", "--lib", "--locked", "--offline", "--release",
               "--target", "wasm32-unknown-unknown",
               "--manifest-path", manifest,
               "--target-dir", target_dir
      end
      system wasm_opt, *wasm_opt_flags, *extra_opt_flags, "-o", out_wasm,
             target_dir/"wasm32-unknown-unknown/release"/bin_name
      out_wasm
    end

    web_dir = buildpath/"web"
    web_env = wasm_env.merge(guest_wasms).merge(
      "CARGO_ENCODED_RUSTFLAGS" => base_wasm_flags.join("\x1f"),
      "CARGO_INCREMENTAL"       => "0",
      "RUNE_CLI"                => buildpath/"rune-cli/bin/rune",
      "WASM_OPT"                => wasm_opt,
    )
    cd "packages/desktop" do
      with_env(web_env) do
        system "pwsh", "scripts/web.ps1", "-NoServe", "-Out", web_dir
      end
    end

    ENV["OPENCODE_WEB_DIR"] = web_dir
    cd "packages/cli" do
      system "bun", "--bun", "./script/build.ts", "--single", "--skip-install", "--skip-ripgrep"
      bin.install Pathname.pwd.glob("dist/cli-*/bin/opencode").first
    end

    generate_completions_from_executable(bin/"opencode", shell_parameter_format: "--completions=")
  end

  test do
    ENV["OPENCODE_DISABLE_AUTOUPDATE"] = "1"
    ENV["OPENCODE_DISABLE_MODELS_FETCH"] = "1"

    assert_match version.to_s, shell_output("#{bin}/opencode --version")

    (testpath/"opencode.json").write <<~JSON
      { "agent": { "brewtest": { "description": "Homebrew test agent", "prompt": "hi" } } }
    JSON
    # The standalone server listens on localhost, so network access can't be denied here
    entries = JSON.parse(shell_output("#{bin}/opencode api --standalone config.get"))
    project = entries.find { |entry| entry["path"] == (testpath/"opencode.json").realpath.to_s }
    assert_equal "hi", project.dig("info", "agents", "brewtest", "system")

    port = free_port
    with_test_process(bin/"opencode", "serve", "--hostname", "127.0.0.1", "--port", port.to_s) do
      html = shell_output("curl --silent --show-error --fail --retry 10 --retry-delay 1 " \
                          "--retry-connrefused http://127.0.0.1:#{port}/")
      assert_match(/src="boot\.js\?v=\h+"/, html)

      system "curl", "--silent", "--show-error", "--fail", "--output", testpath/"app_bg.wasm",
             "http://127.0.0.1:#{port}/app_bg.wasm"
      assert_equal "\x00asm".b, (testpath/"app_bg.wasm").binread(4)
    end
  end
end
