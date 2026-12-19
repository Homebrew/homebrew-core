class Opencode < Formula
  desc "AI coding agent, built for the terminal"
  homepage "https://opencode.ai"
  url "https://github.com/anomalyco/opencode/archive/refs/tags/v2.6.4.tar.gz"
  sha256 "a0bbd1d6f098793f713d7413e2ede9b6ed44099ca724e182f70c007c64a94bf1"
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
  depends_on "llvm" => :build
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
    url "https://github.com/anomalyco/rune/archive/0762f0724dee1661040455f44d7d7178e71410d8.tar.gz"
    version "0762f0724dee1661040455f44d7d7178e71410d8"
    sha256 "ae2991b7e3e661edbf6dd746748c562112e90b280d9bb598905eca15c2eeac63"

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
      with_env(ZIG_GLOBAL_CACHE_DIR: buildpath/"ghostty-vt-zig-cache") do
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

    # Build libghostty-vt for the Rune Web terminal guest using Zig 0.17 offline
    ghostty_vt_prefix = buildpath/"ghostty-vt-out"
    ghostty_vt_cache = buildpath/"ghostty-vt-zig-cache"
    ghostty_vt_rev = resource("ghostty-vt").version.to_s[0, 7]
    cd "ghostty-vt" do
      with_env(ZIG_GLOBAL_CACHE_DIR: ghostty_vt_cache) do
        system formula_opt_bin("zig")/"zig", "build",
               "-Demit-lib-vt=true",
               "-Doptimize=ReleaseSmall",
               "-Dsimd=false",
               "-Dtarget=wasm32-freestanding",
               "-Dcpu=baseline",
               "-Dversion-string=1.4.0-main+#{ghostty_vt_rev}",
               "-Dapp-runtime=none",
               "-Demit-xcframework=false",
               "-Demit-themes=false",
               "--prefix", ghostty_vt_prefix,
               "--cache-dir", buildpath/"ghostty-vt-local-cache"
      end
    end
    ghostty_vt_lib = ghostty_vt_prefix/"lib/libghostty-vt.a"

    resource("wasm-bindgen").stage do
      system "cargo", "install", *std_cargo_args(root: buildpath/"wasm-bindgen")
    end

    rune_cli_root = buildpath/"rune-cli"
    mermaid_target = buildpath/"mermaid-wasm-target"
    spell_target = buildpath/"spell-wasm-target"
    terminal_target = buildpath/"terminal-wasm-target"

    wasm_opt = formula_opt_bin("binaryen")/"wasm-opt"
    wasm_opt_flags = %w[
      -Oz --converge
      --enable-bulk-memory
      --enable-nontrapping-float-to-int
      --enable-sign-ext
      --enable-mutable-globals
      --enable-reference-types
      --enable-multivalue
    ]

    wasm_env = {
      "PATH"                                       => "#{buildpath}/wasm-bindgen/bin:#{ENV["PATH"]}",
      "HOMEBREW_RUSTFLAGS"                         => nil,
      "CC_wasm32_unknown_unknown"                  => formula_opt_bin("llvm")/"clang",
      "AR_wasm32_unknown_unknown"                  => formula_opt_bin("llvm")/"llvm-ar",
      "OBJCOPY"                                    => formula_opt_bin("llvm")/"llvm-objcopy",
      "CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_LINKER" => "wasm-ld",
      "CARGO_NET_OFFLINE"                          => "true",
    }
    base_wasm_flags = ["--sysroot", HOMEBREW_PREFIX]
    mem_64m_flags = [*base_wasm_flags, "-C", "link-arg=--max-memory=67108864"].join("\x1f")
    mem_256m_flags = [*base_wasm_flags, "-C", "link-arg=--max-memory=268435456"].join("\x1f")

    resource("rune").stage do
      with_env(RUNE_CLI_REV: resource("rune").version.to_s) do
        system "cargo", "install", *std_cargo_args(path: "crates/rune-cli", root: rune_cli_root)
      end

      mermaid_env = wasm_env.merge("CARGO_ENCODED_RUSTFLAGS" => mem_64m_flags)
      with_env(mermaid_env) do
        system "cargo", "build", "--lib", "--locked", "--offline", "--release",
               "--target", "wasm32-unknown-unknown",
               "--manifest-path", "tools/mermaid-wasm/Cargo.toml",
               "--target-dir", mermaid_target
      end

      spell_env = wasm_env.merge("CARGO_ENCODED_RUSTFLAGS" => mem_256m_flags)
      with_env(spell_env) do
        system "cargo", "build", "--lib", "--locked", "--offline", "--release",
               "--target", "wasm32-unknown-unknown",
               "--manifest-path", "tools/spell-wasm/Cargo.toml",
               "--target-dir", spell_target
      end
    end

    terminal_env = wasm_env.merge(
      "GHOSTTY_VT_LIB"          => ghostty_vt_lib,
      "CARGO_ENCODED_RUSTFLAGS" => mem_256m_flags,
    )
    with_env(terminal_env) do
      system "cargo", "build", "--lib", "--locked", "--offline", "--release",
             "--target", "wasm32-unknown-unknown",
             "--manifest-path", "packages/desktop/tools/terminal-wasm/Cargo.toml",
             "--target-dir", terminal_target
    end

    mermaid_wasm = buildpath/"mermaid.wasm"
    spell_wasm = buildpath/"spell.wasm"
    terminal_wasm = buildpath/"terminal.wasm"
    system wasm_opt, *wasm_opt_flags, "-o", mermaid_wasm,
           mermaid_target/"wasm32-unknown-unknown/release/mermaid_wasm.wasm"
    system wasm_opt, *wasm_opt_flags, "-o", spell_wasm,
           spell_target/"wasm32-unknown-unknown/release/spell_wasm.wasm"
    system wasm_opt, *wasm_opt_flags, "--enable-extended-const", "-o", terminal_wasm,
           terminal_target/"wasm32-unknown-unknown/release/terminal_wasm.wasm"

    web_dir = buildpath/"web"
    web_env = wasm_env.merge(
      "CARGO_ENCODED_RUSTFLAGS" => base_wasm_flags.join("\x1f"),
      "CARGO_INCREMENTAL"       => "0",
      # Prevent `scripts/web.ps1` from writing outside Homebrew's build sandbox when run in GitHub Actions.
      "GITHUB_STEP_SUMMARY"     => nil,
      "RUNE_CLI"                => rune_cli_root/"bin/rune",
      "MERMAID_WASM"            => mermaid_wasm,
      "SPELL_WASM"              => spell_wasm,
      "TERMINAL_WASM"           => terminal_wasm,
      "WASM_OPT"                => wasm_opt,
    )
    cd "packages/desktop" do
      # Cargo 1.100 changed its internal build-dir layout; match package_id + web-plugins instead of old out_dir path.
      inreplace "scripts/web.ps1",
                /\(\[string\]\$msg\.out_dir -match '[^']*out\$'\)/,
                "([string]$msg.package_id -match 'opencode-desktop' -and " \
                "(Test-Path (Join-Path $msg.out_dir 'web-plugins/index.json')))"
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
