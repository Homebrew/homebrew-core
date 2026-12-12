class Seerr < Formula
  desc "Media request and discovery manager for Plex, Jellyfin, and Emby"
  homepage "https://seerr.dev/"
  url "https://github.com/seerr-team/seerr/archive/refs/tags/v3.5.2.tar.gz"
  sha256 "d4340a2eb2c11e30dc7fbb600eb576e5694226580a3405e2879b768a3b53bb12"
  license "MIT"
  head "https://github.com/seerr-team/seerr.git", branch: "develop"

  depends_on "pnpm" => :build
  depends_on "node@22"

  allow_network_access! :test

  def fetch
    system "pnpm", "fetch"
  end

  def install
    ENV["CI"] = "true"
    ENV["CYPRESS_INSTALL_BINARY"] = "0"
    commit_tag = build.head? ? "develop" : "v#{version}"
    ENV["COMMIT_TAG"] = commit_tag

    system "pnpm", "install", "--offline", "--frozen-lockfile"
    system "pnpm", "exec", "next", "build", "--webpack"
    system "pnpm", "build:server"
    system "pnpm", "install", "--prod", "--offline", "--frozen-lockfile"

    if OS.mac?
      bcrypt_arch = Hardware::CPU.arm? ? "arm64" : "x64"
      bcrypt_prebuilds = buildpath/"node_modules/.pnpm/bcrypt@*/node_modules/bcrypt/prebuilds/darwin-*"
      Dir[bcrypt_prebuilds.to_s].each do |prebuild|
        rm_r prebuild unless prebuild.end_with? "darwin-#{bcrypt_arch}"
      end

      fsevents_arch = Hardware::CPU.arm? ? :arm64 : :x86_64
      fsevents_files = buildpath/"node_modules/.pnpm/fsevents@*/node_modules/fsevents/fsevents.node"
      Dir[fsevents_files.to_s].each do |fsevents|
        MachO::FatFile.new(fsevents).extract(fsevents_arch).write(fsevents)
      end
    end

    libexec.install Dir["*", ".[!.]*"]
    (libexec/"committag.json").write({ commitTag: commit_tag }.to_json)

    seerr = bin/"seerr"
    seerr.write <<~EOS
      #!/bin/bash
      export NODE_ENV="${NODE_ENV:-production}"
      export CONFIG_DIRECTORY="${CONFIG_DIRECTORY:-#{var}/seerr}"
      cd "#{opt_libexec}"
      exec "#{formula_opt_bin("node@22")}/node" "#{opt_libexec}/dist/index.js" "$@"
    EOS
    chmod 0755, seerr
  end

  service do
    run [opt_bin/"seerr"]
    keep_alive true
    working_dir var/"seerr"
    log_path var/"log/seerr.log"
    error_log_path var/"log/seerr.log"
  end

  test do
    require "timeout"

    port = free_port
    server_output = +""
    reader, writer = IO.pipe

    with_env(CONFIG_DIRECTORY: (testpath/"config").to_s, PORT: port.to_s) do
      with_test_process bin/"seerr", out: writer, err: [:child, :out] do
        writer.close
        ready = Timeout.timeout(45) do
          while (line = reader.gets)
            server_output << line
            break true if line.include? "Server ready on port #{port}"
          end
        end
        assert ready, server_output
        assert quiet_system "curl", "--silent", "--fail", "--output", File::NULL,
                            "http://localhost:#{port}/api/v1/settings/public"
      end
    ensure
      reader.close
      writer.close unless writer.closed?
    end
  end
end
