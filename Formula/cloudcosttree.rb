class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.40/cloudcosttree-darwin-arm64"
      sha256 "aa92f6703c1f9da68570e3dbce0708878cea774ce88948fda5c33812ff44c55b"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.40/cloudcosttree-darwin-amd64"
      sha256 "8af1eda2c1158e76f9f8354083137678f97aba29c90a2e305dde6dd4b22fa77f"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.40/cloudcosttree-linux-arm64"
      sha256 "19a27bfc3677a2bc974259d25b5316feaeb2a1b9f9e8cfcf9e5aa31ac0e9e668"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.40/cloudcosttree-linux-amd64"
      sha256 "862bbded9ca2cc57df85ba4d622eb331e7cb3d8155c30f1a6322b8aab1ca7b3a"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.40/prices.json"
    sha256 "acb1e39c609e932a29324c2a42b2e7f5d5db44174264f80477a472917013fb1c"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
