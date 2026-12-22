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
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.47/cloudcosttree-darwin-arm64"
      sha256 "982018b2663469caf327fc909436e44f9dd3b2fad74a289f58384a4f2c8b21b0"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.47/cloudcosttree-darwin-amd64"
      sha256 "1d41092b8927963bdba00ddad8a01d2f727aed74f7045cb04754328578f21a02"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.47/cloudcosttree-linux-arm64"
      sha256 "f2404a94af835cd77114aa45408173834b6630a06c88378073b4c6c262432168"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.47/cloudcosttree-linux-amd64"
      sha256 "01d5373a39cead8e1072b223cbd4b7a8826f4dc8003b3da38f0b7fbfc498be66"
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
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.47/prices.json"
    sha256 "51a53ef0f1ef12540219ba21be234cd4003b385391e6e1f8397b6a2e63c872d9"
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
