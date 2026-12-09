{% set payment_methods = [
    ('credit card', 'credit_card'),
    ('paypal', 'paypal'),
    ('apple pay', 'apple_pay'),
    ('gift card', 'gift_card')
] %}

with payments as (

    select *
    from {{ ref('stg_northvale__payments') }}
    where lower(payment_status) = 'success'

)

select
    order_id,

    {% for method, alias in payment_methods %}
    sum(
        case
            when lower(payment_method) = '{{ method }}'
            then amount
            else 0
        end
    ) as {{ alias }}_amount,
    {% endfor %}

    sum(amount) as total_paid

from payments
group by order_id