# Blaro-UDIT · atajos de construcción. Todo lo hacen los scripts de build/, packages/, apt/ y tests/.
VARIANT ?= aula
SUDO ?= sudo

.PHONY: ayuda arte paquetes iso iso-robot repo pruebas persistencia documentos limpiar

ayuda:
	@echo "make arte          genera las imágenes de la identidad visual (artwork/build)"
	@echo "make paquetes      construye los .deb de los perfiles (out/debs)"
	@echo "make iso           construye la ISO (VARIANT=aula|robot)"
	@echo "make repo          genera el repositorio APT firmado (apt/public)"
	@echo "make pruebas       pruebas estáticas del repositorio"
	@echo "make persistencia  crea persistence.dat para Ventoy (TAM=4096 MB)"
	@echo "make documentos    PDF de los entregables (out/entregables; WSL + Edge)"
	@echo "make limpiar       borra out/ y el directorio de trabajo"

arte:
	artwork/generate.sh

paquetes:
	packages/build.sh

iso:
	$(SUDO) VARIANT=$(VARIANT) build/build-iso.sh

iso-robot:
	$(MAKE) iso VARIANT=robot

repo: paquetes
	apt/publicar.sh out/debs

pruebas:
	tests/estaticas.sh

persistencia:
	$(SUDO) tools/crear-persistencia.sh $(or $(TAM),4096) out/persistence.dat

documentos:
	tools/docs-pdf.sh

limpiar:
	rm -rf out
	$(SUDO) rm -rf /var/tmp/blaro-udit-build
