class CaCertificates < Formula
  desc "Mozilla CA certificate store"
  homepage "https://curl.se/docs/caextract.html"
  url "https://curl.se/ca/cacert-2026-12-03.pem"
  sha256 "e356a5219f234da64b8589947e3a6f1ed9fc0906358c8d354d804bf3c0ff2f12"
  license "MPL-2.0"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?cacert[._-](\d{4}-\d{2}-\d{2})\.pem/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "e2d0b9e7777e9d6b7db45cc8f6268f0f26e450b1f032618206073839351609af"
    sha256 cellar: :any_skip_relocation, all: "82eb52f6bfef137aa2110e1b6fd0f4cdc85f38e135d145859370693332c4c36b"
  end

  deny_network_access!

  EXCLUDED_SPKI_HASHES = %w[
    bd153ed7b0434f6886b17bce8bbe84ed340c7132d702a8f4fa318f756ecbd6f3
    c619e4780ed8e0abeda24ad732567de4383a7ea941338f6d1a7d1b49ac792fe9
    8d417db2dd8bf5e3084d1e3f196d583849d81bdd4c00c70b9d39369e96b8c782
  ].freeze

  def install
    require "openssl"

    certificates = OpenSSL::X509::Certificate.load_file("cacert-#{version}.pem").reject do |certificate|
      EXCLUDED_SPKI_HASHES.include?(Digest::SHA256.hexdigest(certificate.public_key.public_to_der))
    end
    (pkgshare/"cacert.pem").write certificates.map(&:to_pem).join

    post_install = libexec/"post-install"
    post_install.write <<~'BASH'.sub("@EXCLUDED_SPKI_HASHES@", EXCLUDED_SPKI_HASHES.join("|"))
      #!/bin/bash
      # Build a CA bundle from trusted system and Mozilla certificates.
      set -euo pipefail
      shopt -s nullglob

      if [[ "$#" -ne 2 ]]; then
        echo "usage: post-install SOURCE DESTINATION" >&2
        exit 1
      fi

      source_file="$1"
      destination="$2"
      destination_dir="${destination%/*}"
      mkdir -p "$destination_dir"

      # Build beside the destination so the final rename cannot expose a partial bundle.
      work_dir="$(mktemp -d "${destination_dir}/.ca-certificates.XXXXXX")"
      trap 'rm -rf "$work_dir"' EXIT
      bundle_file="$work_dir/cert.pem"
      fingerprints=""
      worker_count=8
      : >"$bundle_file"

      # Split concatenated PEM bundles so each certificate can be validated independently.
      split_certificates() {
        local input_file="$1"
        local output_dir="$2"
        mkdir -p "$output_dir"
        awk -v output_dir="$output_dir" '
          /-----BEGIN CERTIFICATE-----/ {
            certificate = ""
            writing_certificate = 1
          }
          writing_certificate {
            certificate = certificate $0 ORS
          }
          /-----END CERTIFICATE-----/ && writing_certificate {
            output_file = output_dir "/" ++certificate_count ".pem"
            printf "%s", certificate > output_file
            close(output_file)
            writing_certificate = 0
          }
        ' "$input_file"
      }

      # Record the fingerprint and public key hash of a valid certificate beside it.
      inspect_certificate() {
        local certificate_file="$1"
        local openssl_command="$2"
        local purpose="$3"
        local arguments=(-inform pem -noout -fingerprint -sha256 -pubkey)
        local details fingerprint spki_hash
        # Keychain certificates must also be unexpired and trusted for server TLS.
        [[ -n "$purpose" ]] && arguments+=(-purpose -checkend 0)
        details="$("$openssl_command" x509 "${arguments[@]}" <"$certificate_file" 2>/dev/null)" || return 0
        if [[ -n "$purpose" ]]; then
          [[ "$details" == *"SSL server CA : Yes"* ]] || return 0
          /usr/bin/security verify-cert -l -L -c "$certificate_file" -p "$purpose" -R offline &>/dev/null || return 0
        fi
        [[ "$details" =~ [Ff]ingerprint=([0-9A-F:]+) ]] || return 0
        fingerprint="${BASH_REMATCH[1]}"
        spki_hash="$(printf '%s\n' "$details" | "$openssl_command" pkey -pubin -outform der 2>/dev/null |
          "$openssl_command" dgst -sha256 -r)" || return 0
        printf '%s %s\n' "${spki_hash%% *}" "$fingerprint" >"$certificate_file.details"
      }

      # Append the valid, unique certificates from a PEM bundle in their original order.
      append_bundle() {
        local input_file="$1"
        local output_dir="$2"
        local openssl_command="$3"
        local purpose="${4-}"
        local certificate_file spki_hash fingerprint
        split_certificates "$input_file" "$output_dir"
        local certificate_files=("$output_dir"/*.pem)
        local workers=() worker index
        for ((worker = 0; worker < worker_count; worker++)); do
          for ((index = worker; index < ${#certificate_files[@]}; index += worker_count)); do
            inspect_certificate "${certificate_files[index]}" "$openssl_command" "$purpose"
          done &
          workers+=("$!")
        done
        for worker in "${workers[@]}"; do
          wait "$worker"
        done
        for certificate_file in "$output_dir"/*.pem; do
          [[ -f "$certificate_file.details" ]] || continue
          read -r spki_hash fingerprint <"$certificate_file.details"
          [[ "$fingerprints" == *"$fingerprint"* ]] && continue
          # Exclude AAA Certificate Services and the emSign G3 roots by their public keys.
          case "$spki_hash" in
            @EXCLUDED_SPKI_HASHES@) continue ;;
          esac
          fingerprints+="$fingerprint"$'\n'
          cat "$certificate_file"
          printf '\n'
        done >>"$bundle_file"
      }

      # Include only unexpired keychain certificates trusted for server TLS.
      append_keychain() {
        local keychain="$1"
        local purpose="$2"
        /usr/bin/security find-certificate -a -p "$keychain" >"$work_dir/keychain.pem"
        append_bundle "$work_dir/keychain.pem" "$work_dir/keychain-$purpose" /usr/bin/openssl "$purpose"
      }

      if [[ "$(uname -s)" == "Darwin" ]]; then
        # Begin with system trust, then append Mozilla certificates not already present.
        append_keychain "/Library/Keychains/System.keychain" ssl
        append_keychain "/System/Library/Keychains/SystemRootCertificates.keychain" basic
        append_bundle "$source_file" "$work_dir/mozilla" /usr/bin/openssl
      else
        # Merge the first standard system CA bundle found with the Mozilla bundle.
        system_bundle=""
        for candidate in \
          /etc/ssl/certs/ca-certificates.crt \
          /etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem \
          /etc/ssl/ca-bundle.pem; do
          if [[ -f "$candidate" && -r "$candidate" ]]; then
            system_bundle="$candidate"
            break
          fi
        done
        openssl_command="$(command -v openssl || true)"
        if [[ -n "$system_bundle" && -n "$openssl_command" ]]; then
          append_bundle "$system_bundle" "$work_dir/system" "$openssl_command"
          append_bundle "$source_file" "$work_dir/mozilla" "$openssl_command"
        else
          echo "Cannot find a readable system CA bundle or OpenSSL; using Mozilla certificates only." >&2
          output_dir="$work_dir/mozilla"
          split_certificates "$source_file" "$output_dir"
          for certificate_file in "$output_dir"/*.pem; do
            cat "$certificate_file" >>"$bundle_file"
            printf '\n' >>"$bundle_file"
          done
        fi
      fi

      chmod 0644 "$bundle_file"
      mv -f "$bundle_file" "$destination"
    BASH
    chmod 0755, post_install
  end

  post_install_steps do
    run "post-install", args: ["{{pkgshare}}/cacert.pem", "{{pkgetc}}/cert.pem"], base: :libexec
  end

  def caveats
    on_macos do
      <<~EOS
        CA certificates have been bootstrapped using certificates from the system keychain.
      EOS
    end

    on_linux do
      <<~EOS
        CA certificates have been bootstrapped from both the Mozilla CA store and the system CA store at
        one of the following locations, depending on your distro:

          /etc/ssl/certs/ca-certificates.crt                 # Debian/Ubuntu, Alpine Linux, Arch Linux
          /etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem  # RHEL/CentOS/Fedora, Amazon Linux
          /etc/ssl/ca-bundle.pem                             # SUSE/openSUSE

      EOS
    end
  end

  test do
    require "openssl"

    assert_path_exists pkgshare/"cacert.pem"
    assert_path_exists pkgetc/"cert.pem"

    system libexec/"post-install", pkgshare/"cacert.pem", testpath/"cert.pem"

    [pkgshare/"cacert.pem", pkgetc/"cert.pem", testpath/"cert.pem"].each do |bundle|
      certificates = OpenSSL::X509::Certificate.load_file(bundle)
      refute_empty certificates
      spki_hashes = certificates.map do |certificate|
        Digest::SHA256.hexdigest(certificate.public_key.public_to_der)
      end
      assert_empty spki_hashes & EXCLUDED_SPKI_HASHES
    end
  end
end
