#include "qemu/osdep.h"
#include "hw/i2c/i2c.h"
#include "qemu/module.h"
#include "qapi/visitor.h"

#define TYPE_MY_I2C_DEVICE "my-i2c-device"
OBJECT_DECLARE_SIMPLE_TYPE(MyI2CDeviceState, MY_I2C_DEVICE)

struct MyI2CDeviceState {
    I2CSlave parent_obj;
    uint8_t reg;
    bool addr_phase;
};

static int my_i2c_event(I2CSlave *i2c, enum i2c_event event)
{
    MyI2CDeviceState *s = MY_I2C_DEVICE(i2c);
    if (event == I2C_START_SEND) {
        s->addr_phase = true;
    }
    return 0;
}

static uint8_t my_i2c_recv(I2CSlave *i2c)
{
    return MY_I2C_DEVICE(i2c)->reg;
}

static int my_i2c_send(I2CSlave *i2c, uint8_t data)
{
    MyI2CDeviceState *s = MY_I2C_DEVICE(i2c);
    if (s->addr_phase) {
        s->addr_phase = false;
        return 0;
    }
    s->reg = data;
    return 0;
}

static void my_i2c_get_reg(Object *obj, Visitor *v, const char *name, void *opaque, Error **errp)
{
    MyI2CDeviceState *s = MY_I2C_DEVICE(obj);
    uint8_t value = s->reg;
    visit_type_uint8(v, name, &value, errp);
}

static void my_i2c_set_reg(Object *obj, Visitor *v, const char *name, void *opaque, Error **errp)
{
    MyI2CDeviceState *s = MY_I2C_DEVICE(obj);
    uint8_t value;
    if (!visit_type_uint8(v, name, &value, errp)) {
        return;
    }
    s->reg = value;
}

static void my_i2c_device_class_init(ObjectClass *klass, const void *data)
{
    I2CSlaveClass *sc = I2C_SLAVE_CLASS(klass);
    
    sc->event = my_i2c_event;
    sc->recv = my_i2c_recv;
    sc->send = my_i2c_send;
    
    // Добавляем свойство "reg" для QMP
    object_class_property_add(klass, "reg", "uint8",
                              my_i2c_get_reg, my_i2c_set_reg,
                              NULL, NULL);
}

static const TypeInfo my_i2c_device_info = {
    .name = TYPE_MY_I2C_DEVICE,
    .parent = TYPE_I2C_SLAVE,
    .instance_size = sizeof(MyI2CDeviceState),
    .class_init = my_i2c_device_class_init,
};

static void my_i2c_device_register_types(void)
{
    type_register_static(&my_i2c_device_info);
}

type_init(my_i2c_device_register_types)