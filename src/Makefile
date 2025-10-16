#
# Spécifique au Projet
#

PROJECT ?= dbview
BUILD_PATH = ../build
OBJ_PATH = $(BUILD_PATH)/obj
BIN_PATH = $(BUILD_PATH)/bin
LIB_PATH = $(BUILD_PATH)/lib
# LD65_CFG = ../cfg/orix.cfg

KERNEL_PATH = ../../orix-software/
SHELL_PATH = ../../orix-software/
SDK_PATH = ../../orix-sdk/
SDK_LIB_PATH = $(SDK_PATH)/build/lib

LIBS = $(SDK_LIB_PATH)/orix-sdk.lib

START_ADDR ?= 0x0900

VERSION ?= "0.01"
VERBOSE ?= 0

# %<-------------------------------------------------------------------------->%
#               Ne rien modifier au dela de cette ligne
#
TARGET = telestrat

#
# Définition des outils
#

ifeq ($(CC65_HOME),)
	CC = cc65
	AS = ca65
	LD = ld65
	AR = ar65
else
	CC = $(CC65_HOME)/bin/cc65
	AS = $(CC65_HOME)/bin/ca65
	LD = $(CC65_HOME)/bin/ld65
	AR = $(CC65_HOME)/bin/ar65
endif

#
# Définition du fichier de configuration de ld65
#
ifeq ($(LD65_CFG),)
	LD65_CFG = -t $(TARGET)
else
	LD65_CFG := -C $(LD65_CFG)
endif

#
# Définition des options pour les outils
#

ifeq ($(DEBUG),yes)
	# ASFLAGS = -t $(TARGET) -I ../ -I . -I $(SDK_PATH)/macros -I $(SDK_PATH)/include -I $(SHELL_PATH) -I $(KERNEL_PATH) -D VERBOSE_LEVEL=$(VERBOSE) --auto-import --list-bytes 0 -l $(@:.o=.lst) --debug-info
	ASFLAGS = -t $(TARGET) -I ../ -I . -I $(SDK_PATH)/macros -I $(SDK_PATH)/include -I $(SHELL_PATH) -I $(KERNEL_PATH) -D VERBOSE_LEVEL=$(VERBOSE) --list-bytes 0 -l $(@:.o=.lst) --debug-info
	LDFLAGS = $(LD65_CFG)  -Ln $(@).ca.sym -m $(@).map --lib-path $(SDK_LIB_PATH) --lib-path $(LIB_PATH) --start-addr $(START_ADDR)
	# LDFLAGS = -t $(TARGET)  -Ln $(@).ca.sym -m $(@).map --lib-path $(LIB_PATH) --start-addr $(START_ADDR)
else
	ASFLAGS = -t $(TARGET) -I ../ -I . -I $(SDK_PATH)/macros -I $(SDK_PATH)/include -I $(SHELL_PATH) -I $(KERNEL_PATH) -D VERBOSE_LEVEL=$(VERBOSE) --auto-import
	LDFLAGS = $(LD65_CFG) --lib-path $(SDK_LIB_PATH) --lib-path $(LIB_PATH) --start-addr $(START_ADDR)
	# LDFLAGS = -t $(TARGET)  --lib-path $(LIB_PATH) --start-addr $(START_ADDR)
endif

CREATE_DEP = --create-dep $(@:.o=.d)

#
# Cibles make
#

.PHONY: clean mrproper


all: $(BUILD_PATH) $(OBJ_PATH) $(BIN_PATH) $(LIB_PATH) $(BIN_PATH)/$(PROJECT)


configure: $(OBJ_PATH) $(BIN_PATH) $(LIB_PATH)


clean:
	@cd $(OBJ_PATH) && rm -f *.o *.lst *.d
	@cd $(OBJ_PATH)/dbf && rm -f *.o *.lst *.d
	@cd $(BIN_PATH) && rm -f *.sym *.map


mrproper: clean
	@rm -rf $(BIN_PATH)
	@rm -rf $(OBJ_PATH)
	@rm -rf $(LIB_PATH)


#
# Règles Make
#


SRC = $(wildcard *.s)
SRC_DBF = $(wildcard dbf/*.s)
SRC_FNS = $(wildcard fns/*.s)
SRC_NDX = $(wildcard ndx/*.s)
SRC_EXP = $(wildcard export/*.s)

OBJS= $(addprefix $(OBJ_PATH)/, $(patsubst %.s,%.o, $(SRC)))
OBJS_DBF= $(addprefix $(OBJ_PATH)/, $(patsubst %.s,%.o, $(SRC_DBF)))
OBJS_FNS= $(addprefix $(OBJ_PATH)/, $(patsubst %.s,%.o, $(SRC_FNS)))
OBJS_NDX= $(addprefix $(OBJ_PATH)/, $(patsubst %.s,%.o, $(SRC_NDX)))
OBJS_EXP= $(addprefix $(OBJ_PATH)/, $(patsubst %.s,%.o, $(SRC_EXP)))

DEPS := $(OBJS:.o=.d)

#%.o: %.s
$(OBJ_PATH)/%.o: %.s
	@echo "Assemble $<"
	@$(AS) $(ASFLAGS) $(CREATE_DEP) -o $@ $<


$(BIN_PATH)/$(PROJECT): $(OBJS) $(LIBS) $(LIB_PATH)/dbf.lib $(LIB_PATH)/fns.lib $(LIB_PATH)/ndx.lib $(LIB_PATH)/export.lib
	@echo "Create $(PROJECT) (start address = $(START_ADDR))"
	@$(LD) $(LDFLAGS) -o $@ $^ $(LIBS) $(TARGET).lib
ifeq ($(DEBUG),yes)
	@echo "Create $(PROJECT).sym"
	@sed -re 's/al 00(.{4}) \.(.+)$$/\1 \2/' $(BIN_PATH)/$(PROJECT).ca.sym | sort | uniq > $(BIN_PATH)/$(PROJECT).sym
endif

$(LIB_PATH)/dbf.lib: $(OBJS_DBF)
	@echo "Create $@ library"
	@$(AR) r $@ $^

$(LIB_PATH)/fns.lib: $(OBJS_FNS)
	@echo "Create $@ library"
	@$(AR) r $@ $^

$(LIB_PATH)/ndx.lib: $(OBJS_NDX)
	@echo "Create $@ library"
	@$(AR) r $@ $^

$(LIB_PATH)/export.lib: $(OBJS_EXP)
	@echo "Create $@ library"
	@$(AR) r $@ $^

$(LIB_PATH):
	@echo "Create $(LIB_PATH) directory"
	@mkdir -p $(LIB_PATH)

$(OBJ_PATH):
	@echo "Create $(OBJ_PATH) directory"
	@mkdir -p $(OBJ_PATH) $(OBJ_PATH)/dbf
	@mkdir -p $(OBJ_PATH) $(OBJ_PATH)/fns
	@mkdir -p $(OBJ_PATH) $(OBJ_PATH)/ndx
	@mkdir -p $(OBJ_PATH) $(OBJ_PATH)/export

$(BIN_PATH):
	@echo "Create $(BIN_PATH) directory"
	@mkdir -p $(BIN_PATH)

$(BUILD_PATH):
	@echo "Create $(BUILD_PATH) directory"
	@mkdir -p $(BUILD_PATH)

-include $(DEPS)
